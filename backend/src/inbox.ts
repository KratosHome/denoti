import type { Principal, QueueStore } from './store.js';

type Delivery = { type: 'change'; from: string; operationId: string; ciphertext: string };

// One unacknowledged change per sender, at most two per receiving socket.
// Disconnects only release this window. The next socket reads from PostgreSQL.
export class Inbox {
  private readonly waiting = new Set<string>();
  private readonly deferred = new Set<string>();
  private readonly inFlight = new Map<string, { id: string; timer: NodeJS.Timeout }>();
  private reading: string | undefined;
  private running = false;
  private closed = false;

  constructor(
    private readonly store: QueueStore,
    private readonly auth: Principal,
    private readonly send: (frame: Delivery) => boolean,
    private readonly stop: () => void,
  ) {}

  async start() {
    for (const from of await this.store.pendingSenders(this.auth)) this.notify(from);
  }

  notify(from: string) {
    if (this.closed || this.inFlight.has(from) || this.deferred.has(from)) return;
    this.waiting.add(from);
    if (!this.running) void this.drain().catch(this.stop);
  }

  private async drain() {
    this.running = true;
    try {
      while (!this.closed && this.waiting.size && this.inFlight.size < 2) {
        const from = this.waiting.values().next().value!;
        this.waiting.delete(from);
        this.reading = from;
        const packet = await this.store.nextChange(this.auth, from);
        if (this.reading !== from) continue;
        this.reading = undefined;
        if (!packet || this.closed || this.deferred.has(from)) continue;
        // A concurrent notification for this sender is covered by the read
        // after ACK. A notification during an empty read stays in the set.
        this.waiting.delete(from);
        const id = packet.operationId;
        if (!this.send({ type: 'change', from, operationId: id,
          ciphertext: packet.ciphertext.toString('base64') })) return;
        this.inFlight.set(from, { id, timer: setTimeout(this.stop, 30_000).unref() });
      }
    } finally {
      this.running = false;
    }
  }

  expects(from: string, operationId: string) {
    return this.inFlight.get(from)?.id === operationId;
  }

  supersede(from: string, operationId: string) {
    if (this.reading === from) {
      // A SELECT started before deletion may still return the cancelled head.
      this.reading = undefined;
      this.notify(from);
      return;
    }
    const pending = this.inFlight.get(from);
    if (!pending || pending.id !== operationId) return;
    clearTimeout(pending.timer);
    this.inFlight.delete(from);
    this.notify(from);
  }

  defer(from: string, operationId: string) {
    const pending = this.inFlight.get(from);
    if (!pending || pending.id !== operationId) return;
    // A device may still need local verification. Release its slot for other
    // senders without changing any durable state or the packet's deadline.
    if (this.deferred.size >= 16_384) return this.stop();
    this.deferred.add(from);
    clearTimeout(pending.timer);
    this.inFlight.delete(from);
    this.waiting.delete(from);
    if (!this.running) void this.drain().catch(this.stop);
  }

  async acknowledge(from: string, operationId: string, receipt: Buffer) {
    const pending = this.inFlight.get(from);
    if (!pending || pending.id !== operationId) return false;
    const saved = await this.store.acknowledge(this.auth, from, operationId, receipt);
    // Supersession may have already advanced this sender to its next packet.
    if (this.inFlight.get(from) !== pending) return false;
    clearTimeout(pending.timer);
    this.inFlight.delete(from);
    this.notify(from);
    return saved;
  }

  close() {
    this.closed = true;
    this.waiting.clear();
    this.deferred.clear();
    for (const { timer } of this.inFlight.values()) clearTimeout(timer);
    this.inFlight.clear();
  }
}
