import { WebSocket, type RawData } from 'ws';
import { Inbox } from './inbox.js';
import type { Principal, TrustStore } from './store.js';

export const MAX_FRAME = 96 * 1024;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
type Envelope = { type: 'change' | 'ack'; to: string; operationId: string; ciphertext: string };
type Frame = Envelope
  | { type: 'settled'; to: string; operationId: string; confirm?: true }
  | { type: 'supersede'; to: string; operationId: string }
  | { type: 'defer'; to: string; operationId: string };

function decode(raw: RawData, queued: boolean): Frame | null {
  let frame;
  try {
    frame = JSON.parse(raw.toString());
  } catch {
    return null;
  }
  if (!frame || typeof frame !== 'object') return null;
  const { type, to, operationId, ciphertext } = frame;
  if (typeof to !== 'string' || !UUID.test(to) ||
      typeof operationId !== 'string' || !UUID.test(operationId)) return null;
  const fields = Object.keys(frame).length;
  if (queued && fields === 3 && (type === 'settled' || type === 'defer' || type === 'supersede')) {
    return { type, to, operationId };
  }
  if (queued && fields === 4 && type === 'settled' && frame.confirm === true) {
    return { type, to, operationId, confirm: true };
  }
  if (fields !== 4 || (type !== 'change' && type !== 'ack') || typeof ciphertext !== 'string') return null;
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
  inbox?: Inbox;
  rosterRevision?: number;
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

// One active connection per device. The legacy relay and the opt-in durable
// transport have separate presence lists and never forward across versions.
export class Relay {
  private readonly peers = new Map<string, Peer>();
  private readonly heartbeat: NodeJS.Timeout;

  constructor(private readonly store: TrustStore) {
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
    const valid = peer.inbox ? await this.store.trusted(peer.auth) : await this.store.active(peer.auth);
    if (!valid) {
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
      other !== peer && other.auth.profileId === peer.auth.profileId &&
      !!other.inbox === !!peer.inbox && this.current(other));
  }

  // A revision belongs to one socket. No peer identity, keys, feature flags
  // or category choices travel in this hint. GET /v1/trust stays authoritative.
  rosterChanged(profileId: string, exceptDevice?: string) {
    for (const peer of this.peers.values()) {
      if (peer.rosterRevision === undefined || peer.auth.profileId !== profileId ||
          peer.auth.deviceId === exceptDevice || !this.current(peer)) continue;
      void this.validate(peer).then(valid => {
        if (valid && peer.rosterRevision !== undefined && this.current(peer)) {
          send(peer, { type: 'roster', revision: ++peer.rosterRevision });
        }
      }).catch(() => peer.socket.terminate());
    }
  }

  attach(socket: WebSocket, auth: Principal, mode: 'live' | 'queued', rosterEvents = false) {
    const old = this.peers.get(auth.deviceId);
    if (old) {
      this.remove(old);
      old.socket.close(1008);
    }
    const peer: Peer = { socket, auth, alive: true, pending: new Map() };
    if (mode === 'queued') {
      if (rosterEvents) peer.rosterRevision = 0;
      peer.inbox = new Inbox(this.store, auth,
        frame => this.current(peer) && send(peer, frame), () => socket.terminate());
    }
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
      const frame = binary ? null : decode(raw, !!peer.inbox);
      // Receiving an offline backlog can produce fast ACKs. Only responses
      // requested by this socket are exempt from the initiating-frame limit.
      const expected = (frame?.type === 'ack' || frame?.type === 'defer') &&
        peer.inbox?.expects(frame.to, frame.operationId);
      if (!frame || frame.to === auth.deviceId || (!expected && ++count > 100) || ++queued > 8) {
        socket.close(1008);
        return;
      }
      work = work.then(() => this.forward(peer, frame))
        .catch(() => socket.terminate())
        .finally(() => { queued--; });
    });
    const online = this.related(peer);
    send(peer, { type: 'ready', deviceId: auth.deviceId,
      onlineDeviceIds: online.map(p => p.auth.deviceId),
      ...(peer.rosterRevision !== undefined && { rosterRevision: peer.rosterRevision }) });
    for (const other of online) send(other, { type: 'presence', deviceId: auth.deviceId, online: true });
    void peer.inbox?.start().catch(() => socket.terminate());
  }

  private async deferred(sender: Peer, inbox: Inbox, frame: Frame) {
    if (!await this.validate(sender)) return;
    if (!('ciphertext' in frame)) {
      if (frame.type === 'defer') return inbox.defer(frame.to, frame.operationId);
      if (frame.type === 'supersede') {
        const { to, operationId } = frame;
        const removed = await this.store.supersede(sender.auth, to, operationId);
        if (removed) {
          const receiver = this.peers.get(to);
          if (receiver?.auth.profileId === sender.auth.profileId) {
            receiver.inbox?.supersede(sender.auth.deviceId, operationId);
          }
        }
        if (this.current(sender)) {
          send(sender, { type: removed ? 'superseded' : 'unavailable', deviceId: to, operationId });
        }
        return;
      }
      const cleared = await this.store.settle(sender.auth, frame.to, frame.operationId);
      if (frame.confirm && this.current(sender)) {
        send(sender, { type: cleared ? 'cleared' : 'unavailable', deviceId: frame.to, operationId: frame.operationId });
      }
      return;
    }
    const { to, operationId, ciphertext } = frame;
    const from = sender.auth.deviceId;
    const bytes = Buffer.from(ciphertext, 'base64');
    if (frame.type === 'ack') {
      if (!await inbox.acknowledge(to, operationId, bytes)) return;
      const original = this.peers.get(to);
      if (original?.inbox && original.auth.profileId === sender.auth.profileId) {
        try {
          if (await this.validate(original)) {
            send(original, { type: 'ack', from, operationId, ciphertext });
          }
        } catch {
          // The ACK is committed. Reconnecting the original sender makes it
          // replay the envelope and recover the receipt without another edit.
          original.socket.terminate();
        }
      }
      return;
    }

    const result = await this.store.enqueue(sender.auth, to, operationId, bytes);
    if (!result) {
      unavailable(sender, to, operationId);
    } else if (result.type === 'ack') {
      // A previous ACK reached PostgreSQL after the sender had disconnected.
      send(sender, { type: 'ack', from: to, operationId, ciphertext: result.ciphertext.toString('base64') });
    } else {
      send(sender, { type: 'queued', deviceId: to, operationId, expiresAt: result.expiresAt });
      const receiver = this.peers.get(to);
      if (receiver?.auth.profileId === sender.auth.profileId) receiver.inbox?.notify(from);
    }
  }

  private async forward(sender: Peer, frame: Frame) {
    if (!this.current(sender)) return;
    if (sender.inbox) return this.deferred(sender, sender.inbox, frame);
    if (!('ciphertext' in frame)) return;
    const { type, to, operationId, ciphertext } = frame;
    const from = sender.auth.deviceId;
    const recipient = this.peers.get(to);
    const sameProfile = recipient?.auth.profileId === sender.auth.profileId && !recipient.inbox;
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
    peer.inbox?.close();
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
