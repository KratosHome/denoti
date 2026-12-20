-- Only identity and authorization metadata belongs on the relay.
CREATE SCHEMA IF NOT EXISTS denoti;

CREATE TABLE IF NOT EXISTS denoti.profiles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS denoti.login_methods (
  profile_id uuid NOT NULL REFERENCES denoti.profiles(id) ON DELETE CASCADE,
  provider text NOT NULL CHECK (provider IN ('apple', 'google', 'microsoft')),
  issuer text NOT NULL CHECK (issuer LIKE 'https://_%' AND octet_length(issuer) <= 512),
  subject text NOT NULL CHECK (octet_length(subject) BETWEEN 1 AND 255),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (issuer, subject),
  UNIQUE (profile_id, provider)
);

CREATE TABLE IF NOT EXISTS denoti.devices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id uuid NOT NULL REFERENCES denoti.profiles(id) ON DELETE CASCADE,
  platform text NOT NULL CHECK (platform IN ('ios', 'macos', 'android', 'windows', 'linux')),
  created_at timestamptz NOT NULL DEFAULT now(),
  revoked_at timestamptz,
  UNIQUE (profile_id, id)
);

CREATE TABLE IF NOT EXISTS denoti.sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id uuid NOT NULL,
  device_id uuid NOT NULL,
  token_digest bytea NOT NULL UNIQUE CHECK (octet_length(token_digest) = 32),
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL CHECK (expires_at > created_at),
  revoked_at timestamptz,
  FOREIGN KEY (profile_id, device_id)
    REFERENCES denoti.devices(profile_id, id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS sessions_device ON denoti.sessions(profile_id, device_id);
