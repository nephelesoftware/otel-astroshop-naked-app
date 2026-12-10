#!/bin/sh
# Runs once, after init.sql, when the database is first created: gives the monitoring login
# (vortiq, pg_monitor only) the password from POSTGRES_MONITOR_PASSWORD, so no password is kept in
# the repo. Without the variable the login has no password and cannot sign in.
# Postgres's entrypoint sources this file when it is not executable (a ConfigMap mount), so it
# sets no shell options.
if [ -n "${POSTGRES_MONITOR_PASSWORD:-}" ]; then
  psql -v ON_ERROR_STOP=1 -q --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
    -v pw="$POSTGRES_MONITOR_PASSWORD" <<'SQL'
ALTER USER vortiq WITH PASSWORD :'pw';
SQL
fi
