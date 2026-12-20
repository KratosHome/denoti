-- Only the opt-in v2 transport uses this table. A receipt replaces the
-- encrypted change in the same row, preserving deduplication and expiry.
CREATE TABLE IF NOT EXISTS denoti.sync_queue (
  position bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  profile_id uuid NOT NULL,
  sender_id uuid NOT NULL,
  recipient_id uuid NOT NULL,
  operation_id uuid NOT NULL,
  digest bytea NOT NULL CHECK (octet_length(digest) = 32),
  ciphertext bytea CHECK (octet_length(ciphertext) BETWEEN 29 AND 65564),
  receipt bytea CHECK (octet_length(receipt) = 28),
  expires_at timestamptz NOT NULL DEFAULT (statement_timestamp() + interval '720 hours'),
  CHECK (sender_id <> recipient_id),
  CHECK ((ciphertext IS NULL) <> (receipt IS NULL)),
  UNIQUE (profile_id, sender_id, recipient_id, operation_id),
  FOREIGN KEY (profile_id, sender_id) REFERENCES denoti.devices(profile_id, id) ON DELETE CASCADE,
  FOREIGN KEY (profile_id, recipient_id) REFERENCES denoti.devices(profile_id, id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS sync_inbox ON denoti.sync_queue(profile_id, recipient_id, sender_id, position)
  WHERE ciphertext IS NOT NULL;
CREATE INDEX IF NOT EXISTS sync_expiry ON denoti.sync_queue(expires_at);
