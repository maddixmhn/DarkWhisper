#!/usr/bin/env bash
# Installs DarkWhisper with Docker, or updates it. Run it again any time: settings and data are kept.
#
#   curl -fsSL https://raw.githubusercontent.com/maddixmhn/DarkWhisper/develop/deployment/install.sh | bash
#   curl -fsSL …/install.sh | PUBLIC_HOST=chat.example.com VPN_PEERS=alice,bob bash     # private mode
#
# DARKWHISPER_DIR      where to install (default: ./darkwhisper)
# DARKWHISPER_VERSION  such as 5.0.0 (default: the latest release)
set -euo pipefail
main() {
  local repo=maddixmhn/DarkWhisper dir=${DARKWHISPER_DIR:-darkwhisper} version=${DARKWHISPER_VERSION:-} port=3000 f from
  command -v docker >/dev/null && docker compose version >/dev/null 2>&1 || { echo "Install Docker with the compose plugin first: https://docs.docker.com/engine/install/" >&2; exit 1; }
  command -v openssl >/dev/null || { echo "openssl is missing" >&2; exit 1; }
  if [ -z "$version" ]; then
    version=$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" | sed -n 's/.*"tag_name": *"v\([0-9][0-9.]*\)".*/\1/p' | head -1)
    [ -n "$version" ] || { echo "Could not read the latest version. Set DARKWHISPER_VERSION and try again." >&2; exit 1; }
  fi
  echo "DarkWhisper $version in $dir"
  mkdir -p "$dir/deployment/private"; cd "$dir"; umask 077
  from=${DARKWHISPER_SOURCE:-https://raw.githubusercontent.com/$repo/v$version}
  for f in docker-compose.production.yaml docker-compose.private.yaml deployment/private/Caddyfile deployment/private/Corefile .env.example; do
    case "$from" in http*) curl -fsSL -o "$f" "$from/$f" ;; *) cp "$from/$f" "$f" ;; esac
  done
  chmod 644 deployment/private/*

  put() { # name, value: replaces the line in .env or adds it
    if grep -q "^$1=" .env; then awk -v n="$1" -v v="$2" 'index($0, n "=") == 1 { print n "=" v; next } { print }' .env > .env.new && mv .env.new .env; else echo "$1=$2" >> .env; fi
  }
  if [ ! -s .env ]; then
    cp .env.example .env
    put SECRET_KEY_BASE "$(openssl rand -hex 64)"
    put POSTGRES_PASSWORD "$(openssl rand -hex 24)"
    put REDIS_PASSWORD "$(openssl rand -hex 24)"
    put ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY "$(openssl rand -hex 32)"
    put ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY "$(openssl rand -hex 32)"
    put ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT "$(openssl rand -hex 32)"
    put FRONTEND_URL "http://localhost:$port"
    put COMPOSE_FILE docker-compose.production.yaml
  fi
  if [ -n "${PUBLIC_HOST:-}" ]; then
    : "${VPN_PEERS:?Private mode needs the people who may connect, such as VPN_PEERS=alice,bob}"
    put PUBLIC_HOST "$PUBLIC_HOST"; put VPN_PEERS "$VPN_PEERS"; put FRONTEND_URL "https://$PUBLIC_HOST"
    put COMPOSE_FILE docker-compose.production.yaml:docker-compose.private.yaml
  fi
  put DARKWHISPER_VERSION "$version"

  [ "${DARKWHISPER_PULL:-1}" = 0 ] || docker compose pull -q
  docker compose up -d postgres redis
  docker compose run --rm -T rails bundle exec rails db:chatwoot_prepare >prepare.log 2>&1 || { tail -30 prepare.log >&2; exit 1; }
  docker compose up -d
  for _ in $(seq 90); do
    if curl -fs -o /dev/null -m 3 "http://127.0.0.1:$port/health"; then
      echo; echo "Ready. Open $(sed -n 's/^FRONTEND_URL=//p' .env) and create the first administrator."
      ! grep -q '^COMPOSE_FILE=.*private' .env || echo "Each person's VPN key: cd $dir && docker compose exec wireguard /app/show-peer NAME"
      echo "Passwords are in $dir/.env. Keep a copy: without it the database cannot be read."
      return 0
    fi
    sleep 2
  done
  echo "It did not answer in time. Look at: cd $dir && docker compose logs rails" >&2; exit 1
}
main </dev/null
