-- Run once as the API database role after the standard migrations.
CREATE TABLE IF NOT EXISTS denoti.support_receipts (
  id uuid PRIMARY KEY,
  sent boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS support_receipts_created_at ON denoti.support_receipts (created_at);
