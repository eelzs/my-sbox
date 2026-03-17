#!/usr/bin/env bash
set -euo pipefail

protocol_vless_reality_render() {
  cat <<EOF
{
  "type": "vless",
  "tag": "in-vless-reality",
  "listen": "${VLESS_LISTEN:-0.0.0.0}",
  "listen_port": ${VLESS_PORT:-443},
  "users": [{"uuid": "${VLESS_UUID:-11111111-1111-1111-1111-111111111111}", "flow": "xtls-rprx-vision"}],
  "tls": {
    "enabled": true,
    "server_name": "${SERVER_NAME:-example.com}",
    "reality": {
      "enabled": true,
      "handshake": {"server": "${REALITY_HANDSHAKE_SERVER:-www.cloudflare.com}", "server_port": ${REALITY_HANDSHAKE_PORT:-443}},
      "private_key": "${REALITY_PRIVATE_KEY:-replace_with_private_key}",
      "short_id": ["${REALITY_SHORT_ID:-0123456789abcdef}"]
    }
  }
}
EOF
}
