import { WebSocket, type RawData } from 'ws';
import type { Principal, Store } from './store.js';

export const MAX_FRAME = 96 * 1024;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
type Frame = { type: 'change' | 'ack'; to: string; operationId: string; ciphertext: string };

function decode(raw: RawData): Frame | null {
  let frame;
  try {
    frame = JSON.parse(raw.toString());
  } catch {
    return null;
  }
  if (!frame || typeof frame !== 'object' || Object.keys(frame).length !== 4) return null;
  const { type, to, operationId, ciphertext } = frame;
  if ((type !== 'change' && type !== 'ack') ||
      typeof to !== 'string' || !UUID.test(to) ||
      typeof operationId !== 'string' || !UUID.test(operationId) ||
      typeof ciphertext !== 'string') return null;
  // Only structural checks are possible here. The endpoints authenticate the envelope.
  const bytes = Buffer.from(ciphertext, 'base64');
  if (bytes.toString('base64') !== ciphertext ||
      (type === 'ack' ? bytes.length !== 28 : bytes.length < 29 || bytes.length > 65564)) return null;
  return { type, to, operationId, ciphertext };
}

type Pending = { operationId: string; timer: NodeJS.Timeout };
type Peer = {
  auth: Principal;
  socket: WebSocket;
  alive: boolean;
  pending: Map<string, Pending>;
};

function send(peer: Peer, message: object): boolean {
  if (peer.socket.readyState !== WebSocket.OPEN) return false;
  if (peer.socket.bufferedAmount > MAX_FRAME * 2) {
    peer.socket.terminate();
    return false;
  }
  peer.socket.send(JSON.stringify(message));
  return true;
}

function unavailable(sender: Peer, deviceId: string, operationId: string) {
  send(sender, { type: 'unavailable', deviceId, operationId });
}

function clearPending(sender: Peer, deviceId: string) {
  const entry = sender.pending.get(deviceId);
  if (entry) {
    clearTimeout(entry.timer);
    sender.pending.delete(deviceId);
  }
  return entry;
}

// One process, one active connection per device. Only IDs of in-flight operations
// are retained until ACK, disconnect or timeout. Never spool a packet for later.
export class Relay {
  private readonly peers = new Map<string, Peer>();
  private readonly heartbeat: NodeJS.Timeout;

  constructor(private readonly store: Store) {
    this.heartbeat = setInterval(() => {
      for (const peer of this.peers.values()) {
        if (!peer.alive) {
          peer.socket.terminate();
          continue;
        }
        if (peer.socket.readyState !== WebSocket.OPEN) continue;
        peer.alive = false;
        peer.socket.ping();
        void this.validate(peer).catch(() => peer.socket.terminate());
      }
    }, 15_000).unref();
  }

  private async validate(peer: Peer) {
    if (!await this.store.active(peer.auth)) {
      this.remove(peer);
      peer.socket.close(1008);
      return false;
    }
    return this.current(peer);
  }

  private current(peer: Peer) {
    return this.peers.get(peer.auth.deviceId) === peer && peer.socket.readyState === WebSocket.OPEN;
  }

  private related(peer: Peer) {
    return [...this.peers.values()].filter(other =>
      other !== peer && other.auth.profileId === peer.auth.profileId && this.current(other));
  }

  attach(socket: WebSocket, auth: Principal) {
    const old = this.peers.get(auth.deviceId);
    if (old) {
      this.remove(old);
      old.socket.close(1008);
    }
    const peer: Peer = { socket, auth, alive: true, pending: new Map() };
    this.peers.set(auth.deviceId, peer);
    socket.on('pong', () => { peer.alive = true; });
    socket.once('close', () => this.remove(peer));
    // Bound work while waiting for PostgreSQL and process frames in wire order.
    let work = Promise.resolve();
    let queued = 0;
    let windowStart = Date.now();
    let count = 0;
    socket.on('message', (raw, binary) => {
      if (!this.current(peer)) return;
      if (Date.now() - windowStart >= 1000) {
        windowStart = Date.now();
        count = 0;
      }
      const frame = binary ? null : decode(raw);
      if (!frame || frame.to === auth.deviceId || ++count > 100 || ++queued > 8) {
        socket.close(1008);
        return;
      }
      work = work.then(() => this.forward(peer, frame))
        .catch(() => socket.terminate())
        .finally(() => { queued--; });
    });
    const online = this.related(peer);
    send(peer, { type: 'ready', deviceId: auth.deviceId,
      onlineDeviceIds: online.map(p => p.auth.deviceId) });
    for (const other of online) send(other, { type: 'presence', deviceId: auth.deviceId, online: true });
  }

  private async forward(sender: Peer, frame: Frame) {
    if (!this.current(sender)) return;
    const { type, to, operationId, ciphertext } = frame;
    const from = sender.auth.deviceId;
    const recipient = this.peers.get(to);
    const sameProfile = recipient?.auth.profileId === sender.auth.profileId;
    const [, available] = await Promise.all([
      this.validate(sender),
      sameProfile ? this.validate(recipient) : false,
    ]);
    if (!this.current(sender)) return;
    if (!recipient || !available || !this.current(recipient)) {
      if (type === 'change') unavailable(sender, to, operationId);
      return;
    }

    if (type === 'ack') {
      if (recipient.pending.get(from)?.operationId !== operationId) return;
      clearPending(recipient, from);
      send(recipient, { type, from, operationId, ciphertext });
      return;
    }

    const pending = sender.pending.get(to);
    if (pending && pending.operationId !== operationId) {
      unavailable(sender, to, operationId);
      return;
    }
    clearPending(sender, to);
    if (!send(recipient, { type, from, operationId, ciphertext })) {
      unavailable(sender, to, operationId);
      return;
    }
    const timer = setTimeout(() => {
      sender.pending.delete(to);
      unavailable(sender, to, operationId);
    }, 30_000).unref();
    sender.pending.set(to, { operationId, timer });
  }

  private remove(peer: Peer) {
    const deviceId = peer.auth.deviceId;
    if (this.peers.get(deviceId) !== peer) return;
    this.peers.delete(deviceId);
    for (const entry of peer.pending.values()) clearTimeout(entry.timer);
    peer.pending.clear();
    for (const other of this.related(peer)) {
      const lost = clearPending(other, deviceId);
      if (lost) unavailable(other, deviceId, lost.operationId);
      send(other, { type: 'presence', deviceId, online: false });
    }
  }

  disconnect(profileId: string, deviceId?: string) {
    for (const peer of this.peers.values()) {
      if (peer.auth.profileId === profileId && (!deviceId || peer.auth.deviceId === deviceId)) {
        this.revoke(peer.auth);
      }
    }
  }

  revoke(auth: Principal) {
    const peer = this.peers.get(auth.deviceId);
    if (peer && peer.auth.sessionId === auth.sessionId) {
      this.remove(peer);
      peer.socket.close(1008);
    }
  }

  close() {
    clearInterval(this.heartbeat);
    for (const peer of this.peers.values()) {
      this.remove(peer);
      peer.socket.terminate();
    }
  }
}
