#!/usr/bin/env bash
# Proves private mode with a real WireGuard client: customers reach the widget, only the tunnel reaches the dashboard.
set -euo pipefail
cd "$(dirname "$0")/../.."
export PUBLIC_HOST=desk.test SITE_ADDRESS=http://desk.test UPSTREAM=stub:80 VPN_PEERS=alice VPN_HOST=172.30.7.2 COMPOSE_PROJECT_NAME=private-test
c() { docker compose -f docker-compose.private.yaml -f deployment/private/test.yaml "$@"; }
trap 'c down -v --remove-orphans >/dev/null 2>&1' EXIT
c up -d caddy dns wireguard stub outsider
for _ in $(seq 60); do c exec -T wireguard test -s /config/peer_alice/peer_alice.conf 2>/dev/null && break; sleep 1; done
c up -d client; sleep 8
fail=0
check() { # who, path, expected status
  local got; got=$(c exec -T "$1" curl -s -m 8 -o /dev/null -w '%{http_code}' ${4:-} "http://desk.test$2" || true)
  if [ "$got" = "$3" ]; then echo "ok   $1 $2 $got"; else echo "FAIL $1 $2 got $got, expected $3"; fail=1; fi
}
for p in /widget /api/v1/widget/config /webhooks/telegram/x /hc/help/en /cable; do check outsider "$p" 200; done
for p in / /app /app/login /auth/sign_in /super_admin /monitoring/sidekiq /api/v1/accounts/1/conversations /platform/api/v1/users /api /installation/onboarding /widget/../app /widget/%2e%2e/app /widget%2F..%2Fapp /WIDGET/../super_admin //app; do check outsider "$p" 404 --path-as-is; done
got=$(c exec -T outsider curl -s -m 8 -o /dev/null -w '%{http_code}' -H 'X-Forwarded-For: 172.30.7.2' http://desk.test/app); [ "$got" = 404 ] && echo "ok   forged address refused" || { echo "FAIL forged address got $got"; fail=1; }
for p in /app /super_admin /widget; do check client "$p" 200; done
[ $fail = 0 ] || c logs client wireguard dns | tail -60
exit $fail
