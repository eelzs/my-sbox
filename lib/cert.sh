#!/usr/bin/env bash
set -euo pipefail

cert_self_sign() {
  local domain="${1:-localhost}"
  local cert_dir="$SB_CERTS_DIR/$domain"
  mkdir -p "$cert_dir"
  require_cmd openssl

  openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
    -keyout "$cert_dir/privkey.pem" \
    -out "$cert_dir/fullchain.pem" \
    -subj "/CN=${domain}" >/dev/null 2>&1

  state_set CERT_PROVIDER self
  state_set CERT_DOMAIN "$domain"
  log "self-signed cert ready: $cert_dir"
}

cert_issue_acme() {
  local domain="$1"
  warn "ACME flow is not implemented yet in MVP. Use: sbctl cert self-sign ${domain}"
  return 1
}

cert_paths() {
  state_load
  local domain="${CERT_DOMAIN:-localhost}"
  echo "$SB_CERTS_DIR/$domain/fullchain.pem|$SB_CERTS_DIR/$domain/privkey.pem"
}
