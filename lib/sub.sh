#!/usr/bin/env bash
set -euo pipefail

sub_export() {
  local out="${1:-$SB_HOME/subscriptions.txt}"
  state_load
  validate_env_file "$SB_PROFILE"
  # shellcheck disable=SC1090
  [[ -f "$SB_PROFILE" ]] && source "$SB_PROFILE"

  local host="${SERVER_HOST:-127.0.0.1}"
  local sni="${SERVER_NAME:-example.com}"

  : >"$out"

  IFS=',' read -r -a arr <<<"${ENABLED_PROTOCOLS:-}"
  for p in "${arr[@]}"; do
    case "$p" in
      vless-reality)
        ensure_not_placeholder "REALITY_PUBLIC_KEY" "${REALITY_PUBLIC_KEY:-}"
        cat >>"$out" <<EOF
vless://${VLESS_UUID:-11111111-1111-1111-1111-111111111111}@${host}:${VLESS_PORT:-443}?encryption=none&security=reality&sni=${sni}&fp=chrome&pbk=${REALITY_PUBLIC_KEY:-replace_with_public_key}&sid=${REALITY_SHORT_ID:-0123456789abcdef}&type=tcp&flow=xtls-rprx-vision#my-sbox-vless-reality
EOF
        ;;
      vmess-ws-tls)
        local vmess_json vmess_b64
        vmess_json=$(cat <<EOF
{"v":"2","ps":"my-sbox-vmess","add":"${host}","port":"${VMESS_PORT:-8443}","id":"${VMESS_UUID:-22222222-2222-2222-2222-222222222222}","aid":"0","scy":"auto","net":"ws","type":"none","host":"${sni}","path":"${VMESS_WS_PATH:-/ws}","tls":"tls","sni":"${sni}"}
EOF
)
        vmess_b64=$(printf '%s' "$vmess_json" | tr -d '\n' | base64 | tr -d '\n')
        echo "vmess://${vmess_b64}" >>"$out"
        ;;
      hysteria2)
        cat >>"$out" <<EOF
hysteria2://${HY2_PASSWORD:-change_me_hy2_password}@${host}:${HY2_PORT:-4443}/?sni=${sni}&insecure=1#my-sbox-hy2
EOF
        ;;
      *) ;;
    esac
  done

  log "subscription exported: $out"
}
