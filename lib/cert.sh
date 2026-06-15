#!/usr/bin/env bash
set -euo pipefail

cert_self_sign() {
  local domain="${1:-localhost}"
  local cert_dir="$SB_CERTS_DIR/$domain"
  mkdir -p "$cert_dir"
  require_cmd openssl

  if ! openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
    -keyout "$cert_dir/privkey.pem" \
    -out "$cert_dir/fullchain.pem" \
    -subj "/CN=${domain}" >/dev/null 2>&1; then
    die "failed to generate self-signed certificate for $domain"
  fi

  state_set CERT_PROVIDER self
  state_set CERT_DOMAIN "$domain"
  log "self-signed cert ready: $cert_dir"
}

cert_issue_acme() {
  local domain="$1"
  [[ -n "$domain" ]] || die "usage: sbctl cert acme <domain>"
  require_cmd acme.sh

  local cert_dir="$SB_CERTS_DIR/$domain"
  mkdir -p "$cert_dir"

  if acme.sh --issue -d "$domain" --standalone --keylength ec-256; then
    acme.sh --install-cert -d "$domain" --ecc \
      --fullchain-file "$cert_dir/fullchain.pem" \
      --key-file "$cert_dir/privkey.pem"
    state_set CERT_PROVIDER acme
    state_set CERT_DOMAIN "$domain"
    log "acme cert installed: $cert_dir"
  else
    die "acme issue failed for domain=$domain"
  fi
}

cert_paths() {
  state_load
  local domain="${CERT_DOMAIN:-localhost}"
  local fullchain="$SB_CERTS_DIR/$domain/fullchain.pem"
  local privkey="$SB_CERTS_DIR/$domain/privkey.pem"
  echo "$fullchain|$privkey"
}
