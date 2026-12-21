-- Protocol support only. Rule contents travel inside sealed journal changes.
ALTER TABLE denoti.devices ADD COLUMN IF NOT EXISTS app_rules boolean NOT NULL DEFAULT false;
