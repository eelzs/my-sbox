#!/usr/bin/env bash
set -euo pipefail

protocol_hysteria2_render() {
  local cert="${1}" key="${2}"
  cat <<EOF
{
  "type": "hysteria2",
  "tag": "in-hy2",
  "listen": "${HY2_LISTEN:-0.0.0.0}",
  "listen_port": ${HY2_PORT:-4443},
  "users": [{"password": "${HY2_PASSWORD:-change_me_hy2_password}"}],
  "tls": {
    "enabled": true,
    "certificate_path": "${cert}",
    "key_path": "${key}",
    "server_name": "${SERVER_NAME:-example.com}"
  }
}
EOF
}
