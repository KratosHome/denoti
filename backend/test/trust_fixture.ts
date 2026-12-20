import type { AuthStore, TrustStore } from '../src/store.js';

export const noTrust: Omit<TrustStore, keyof AuthStore> = {
  async enqueue() { return null; },
  async pendingSenders() { return []; },
  async nextChange() { return null; },
  async acknowledge() { return false; },
  async settle() { return false; },
  async supersede() { return false; },
  async purgeQueue() { return 0; },
  async trustDevices() { return []; },
  async enroll() { return false; },
  async approve() { return false; },
  async trusted() { return false; },
  async renew() { return null; },
  async rotate() { return null; },
  async revokeDevice() { return false; },
  async deleteProfile() { return false; },
};
