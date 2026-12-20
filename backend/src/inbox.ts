import type { Principal, QueueStore } from './store.js';

type Delivery = { type: 'change'; from: string; operationId: string; ciphertext: string };

// One unacknowledged change per sender, at most two per receiving socket.
// Disconnects only release this window. The next socket reads from PostgreSQL.
export class Inbox {
  private readonly waiting = new Set<string>();
  private readonly inFlight = new Map<string, { id: string; timer: NodeJS.Timeout }>();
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
    if (this.closed || this.inFlight.has(from)) return;
    this.waiting.add(from);
    if (!this.running) void this.drain().catch(this.stop);
  }

  private async drain() {
    this.running = true;
    try {
      while (!this.closed && this.waiting.size && this.inFlight.size < 2) {
        const from = this.waiting.values().next().value!;
        this.waiting.delete(from);
        const packet = await this.store.nextChange(this.auth, from);
        if (!packet || this.closed) continue;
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

  async acknowledge(from: string, operationId: string, receipt: Buffer) {
    const pending = this.inFlight.get(from);
    if (!pending || pending.id !== operationId) return false;
    const saved = await this.store.acknowledge(this.auth, from, operationId, receipt);
    clearTimeout(pending.timer);
    this.inFlight.delete(from);
    this.notify(from);
    return saved;
  }

  close() {
    this.closed = true;
    this.waiting.clear();
    for (const { timer } of this.inFlight.values()) clearTimeout(timer);
    this.inFlight.clear();
  }
}
