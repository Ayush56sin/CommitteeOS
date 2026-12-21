#!/bin/sh
set -eu
: "${PGHOST:?}" "${PGDATABASE:?}" "${PGUSER:?}" "${PGPASSWORD:?}" "${JWT_SECRET:?}"
export DB_URL="jdbc:postgresql://$PGHOST:5432/$PGDATABASE"
export DB_USERNAME="$PGUSER" DB_PASSWORD="$PGPASSWORD"
export FRONTEND_URL="${RENDER_EXTERNAL_URL:-http://localhost:$PORT}"
# Only the hash goes to PostgreSQL. Restarts never reset a changed password.
if [ -n "${PILOT_ADMIN_PASSWORD:-}" ]; then
  hash=$(printf '%s\n' "$PILOT_ADMIN_PASSWORD" | htpasswd -niBC 11 pilot)
  export PILOT_HASH="${hash#pilot:}"
fi
psql -X -q -1 -v ON_ERROR_STOP=1 -f pilot.sql
unset PILOT_ADMIN_PASSWORD PILOT_HASH PGPASSWORD
sed "s/__PORT__/$PORT/g" pilot.conf > /tmp/nginx.conf
nginx -c /tmp/nginx.conf
exec java -Xmx210m -Xss512k -XX:+UseSerialGC -XX:ActiveProcessorCount=2 \
  -jar api.jar --server.address=127.0.0.1 --server.port=8080 \
  --server.tomcat.threads.max=20 --spring.datasource.hikari.maximum-pool-size=4 \
  --spring.datasource.hikari.minimum-idle=1
