#!/usr/bin/env bash
# Verify the running database without printing Compose settings or container secrets.
set -euo pipefail
cd "$(dirname "$0")/.."
fail() { echo "$*" >&2; exit 1; }

cid=$(docker compose ps --quiet db)
[[ -n "$cid" && "$cid" != *$'\n'* ]] || fail 'Expected one running database.'
inspect_db() { docker inspect --type container --format "$1" "$cid"; }
[[ $(inspect_db '{{.State.Health.Status}}') == healthy ]] || fail 'PostgreSQL is not healthy.'
[[ $(inspect_db '{{if .HostConfig.PortBindings}}bound{{else}}none{{end}}') == none ]] || fail 'Unexpected database port binding.'
ports=$(docker port "$cid")
[[ -z "$ports" ]] || fail 'Published database port detected.'
[[ $(inspect_db '{{len .NetworkSettings.Networks}}') == 1 ]] || fail 'Unexpected database network count.'
network=$(inspect_db '{{range .NetworkSettings.Networks}}{{.NetworkID}}{{end}}')
[[ $(docker network inspect --format '{{.Internal}}' "$network") == true ]] || fail 'Database network is not internal.'
volume=$(inspect_db '{{range .Mounts}}{{if eq .Destination "/var/lib/postgresql/data"}}{{.Name}}{{end}}{{end}}')
[[ "$volume" == denoti_db-data ]] || fail 'Unexpected PostgreSQL data volume.'

# Connect over the private bridge, not a trusted Unix socket. Credentials never leave db.
db_query() {
  docker compose exec -T --user postgres db sh -eu -c '
    test -n "$POSTGRES_PASSWORD" && test -n "$DENOTI_DB_PASSWORD" || exit 1
    test "$POSTGRES_PASSWORD" != "$DENOTI_DB_PASSWORD"
    case "$1" in
      postgres) export PGPASSWORD="$POSTGRES_PASSWORD" ;;
      denoti) export PGPASSWORD="$DENOTI_DB_PASSWORD" ;;
      *) exit 1 ;;
    esac
    export PGCONNECT_TIMEOUT=5
    if PGPASSWORD="" PGPASSFILE=/dev/null psql -X -w -qAt -h db -U "$1" -d denoti -c "SELECT 1" </dev/null >/dev/null 2>&1; then
      echo "Database accepted a connection without a password." >&2
      exit 1
    fi
    exec psql -X -w -qAt -v ON_ERROR_STOP=1 -h db -U "$1" -d denoti
  ' sh "$1"
}

version=$(db_query postgres <<'SQL'
SELECT current_setting('server_version_num')
WHERE current_user = 'postgres' AND current_database() = 'denoti'
  AND NOT EXISTS (SELECT 1 FROM pg_hba_file_rules WHERE error IS NOT NULL)
  AND EXISTS (SELECT 1 FROM pg_hba_file_rules
              WHERE type = 'host' AND address = 'all' AND auth_method = 'scram-sha-256');
SQL
)
[[ "$version" =~ ^16[0-9]{4}$ ]] || fail 'Check PostgreSQL 16 and host authentication.'
result=$(db_query denoti <<'SQL'
BEGIN;
SET LOCAL statement_timeout = '10s';
CREATE SCHEMA denoti_deploy_probe;
CREATE TABLE denoti_deploy_probe.check_write (n integer);
INSERT INTO denoti_deploy_probe.check_write VALUES (1);
SELECT 'ok' FROM pg_roles
WHERE rolname = current_user AND current_user = 'denoti' AND current_database() = 'denoti'
  AND rolcanlogin AND NOT (rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls)
  AND NOT EXISTS (SELECT 1 FROM pg_auth_members WHERE member = pg_roles.oid)
  AND inet_server_addr() IS NOT NULL AND inet_server_addr() <> '127.0.0.1'::inet
  AND (SELECT sum(n) FROM denoti_deploy_probe.check_write) = 1;
ROLLBACK;
SQL
)
[[ "$result" == ok ]] || fail 'Unexpected application role or permissions.'
printf 'POSTGRES_VERSION_NUM=%s\n' "$version"
echo 'DB_HEALTH=healthy'
echo 'DB_ROLE=denoti'
echo 'DB_ROLE_CHECK=passed'
echo 'DB_WRITE_TEST=rolled_back'
echo 'DB_STORAGE=denoti_db-data'
echo 'DB_NETWORK=internal'
echo 'DB_PUBLISHED_PORTS=none'
