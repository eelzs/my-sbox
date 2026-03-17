#!/usr/bin/env bash
set -euo pipefail

protocol_vmess_ws_tls_render() {
  local cert="${1}" key="${2}"
  cat <<EOF
{
  "type": "vmess",
  "tag": "in-vmess-ws-tls",
  "listen": "${VMESS_LISTEN:-0.0.0.0}",
  "listen_port": ${VMESS_PORT:-8443},
  "users": [{"uuid": "${VMESS_UUID:-22222222-2222-2222-2222-222222222222}", "alterId": 0}],
  "transport": {"type": "ws", "path": "${VMESS_WS_PATH:-/ws}"},
  "tls": {
    "enabled": true,
    "certificate_path": "${cert}",
    "key_path": "${key}",
    "server_name": "${SERVER_NAME:-example.com}"
  }
}
EOF
}
