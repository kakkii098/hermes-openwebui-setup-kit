#!/bin/sh
set -eu
MEM0_URL="${MEM0_URL:-http://mem0:8000}"
json_escape() {
  printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/\t/\\t/g'
}
echo "mem0_init: waiting for mem0 API at ${MEM0_URL} ..."
READY=""
for i in $(seq 1 60); do
  STATUS=$(curl -s -m 5 "${MEM0_URL}/auth/setup-status" || true)
  case "${STATUS}" in
    *needsSetup*true*) READY=yes; break ;;
  esac
  sleep 2
done
if [ -z "${READY}" ]; then
  echo "mem0_init: mem0 API did not report needsSetup:true; skipping registration."
  exit 0
fi
NAME=$(json_escape "${MEM0_ADMIN_NAME}")
EMAIL=$(json_escape "${MEM0_ADMIN_EMAIL}")
PASS=$(json_escape "${MEM0_ADMIN_PASSWORD}")
echo "mem0_init: registering admin account ..."
RESP=$(curl -sS -w '\nHTTP_STATUS:%{http_code}' -X POST "${MEM0_URL}/auth/register" \
  -H 'Content-Type: application/json' \
  --data-binary "{\"name\":\"${NAME}\",\"email\":\"${EMAIL}\",\"password\":\"${PASS}\"}") || true
echo "${RESP}"