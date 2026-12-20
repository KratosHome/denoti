-- Existing devices are provisional. No private key or raw token reaches these columns.
ALTER TABLE denoti.devices ADD COLUMN IF NOT EXISTS trusted_at timestamptz;
ALTER TABLE denoti.devices ADD COLUMN IF NOT EXISTS pending_until timestamptz;
ALTER TABLE denoti.devices ADD COLUMN IF NOT EXISTS public_key bytea
  CONSTRAINT valid_device_enrollment CHECK (
    (public_key IS NULL AND trusted_at IS NULL AND pending_until IS NULL)
    OR (public_key IS NOT NULL AND octet_length(public_key) = 32
        AND ((trusted_at IS NULL) <> (pending_until IS NULL)))
  );

CREATE UNIQUE INDEX IF NOT EXISTS devices_profile_key
  ON denoti.devices(profile_id, public_key) WHERE public_key IS NOT NULL;

-- One device is one sign-in family. Retired digests identify replays after rotation.
ALTER TABLE denoti.sessions ADD COLUMN IF NOT EXISTS refresh_expires_at timestamptz;
ALTER TABLE denoti.sessions ADD COLUMN IF NOT EXISTS refresh_digest bytea
  CONSTRAINT valid_refresh_grant CHECK (
    (refresh_digest IS NULL AND refresh_expires_at IS NULL)
    OR (refresh_digest IS NOT NULL AND octet_length(refresh_digest) = 32
        AND refresh_expires_at IS NOT NULL AND refresh_expires_at > created_at)
  );

CREATE UNIQUE INDEX IF NOT EXISTS sessions_refresh
  ON denoti.sessions(refresh_digest) WHERE refresh_digest IS NOT NULL;
