#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/protocol/vless_reality.sh"
# shellcheck disable=SC1091
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/protocol/vmess_ws_tls.sh"
# shellcheck disable=SC1091
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/protocol/hysteria2.sh"

render_config() {
  state_load
  validate_env_file "$SB_PROFILE"
  # shellcheck disable=SC1090
  [[ -f "$SB_PROFILE" ]] && source "$SB_PROFILE"

  local cert key
  IFS='|' read -r cert key < <(cert_paths)

  local inbounds=()
  IFS=',' read -r -a arr <<<"${ENABLED_PROTOCOLS:-}"
  for p in "${arr[@]}"; do
    case "$p" in
      vless-reality)
        ensure_not_placeholder "REALITY_PRIVATE_KEY" "${REALITY_PRIVATE_KEY:-}"
        local reality_json
        reality_json=$(protocol_vless_reality_render)
        if ! echo "$reality_json" | python3 -m json.tool >/dev/null 2>&1; then
          die "invalid JSON for vless-reality protocol"
        fi
        inbounds+=("$reality_json")
        ;;
      vmess-ws-tls)
        [[ -f "$cert" && -f "$key" ]] || die "cert/key not found for vmess-ws-tls, run: sbctl cert self-sign <domain>"
        local vmess_json
        vmess_json=$(protocol_vmess_ws_tls_render "$cert" "$key")
        if ! echo "$vmess_json" | python3 -m json.tool >/dev/null 2>&1; then
          die "invalid JSON for vmess-ws-tls protocol"
        fi
        inbounds+=("$vmess_json")
        ;;
      hysteria2)
        [[ -f "$cert" && -f "$key" ]] || die "cert/key not found for hysteria2, run: sbctl cert self-sign <domain>"
        local hy2_json
        hy2_json=$(protocol_hysteria2_render "$cert" "$key")
        if ! echo "$hy2_json" | python3 -m json.tool >/dev/null 2>&1; then
          die "invalid JSON for hysteria2 protocol"
        fi
        inbounds+=("$hy2_json")
        ;;
      *) warn "unknown protocol ignored: $p" ;;
    esac
  done

  [[ ${#inbounds[@]} -gt 0 ]] || die "no valid protocols enabled"

  local ts release_dir out_file
  ts="$(date +%Y%m%d-%H%M%S)"
  release_dir="$SB_RELEASES_DIR/$ts"
  mkdir -p "$release_dir"
  out_file="$release_dir/sing-box.json"

  {
    echo '{'
    echo '  "log": {"level": "info"},'
    echo '  "inbounds": ['
    local i
    for i in "${!inbounds[@]}"; do
      printf '    %s' "${inbounds[$i]}"
      [[ "$i" -lt $((${#inbounds[@]} - 1)) ]] && printf ','
      printf '\n'
    done
    echo '  ],'
    echo '  "outbounds": ['
    echo '    {"type": "direct", "tag": "direct"},'
    echo '    {"type": "block", "tag": "block"}'
    echo '  ]'
    echo '}'
  } >"$out_file"

  if command -v sing-box >/dev/null 2>&1; then
    sing-box check -c "$out_file" >/dev/null
    log "sing-box check ok"
  else
    warn "sing-box not installed, skip syntax check"
  fi

  cp "$out_file" "$SB_ACTIVE_CONFIG"
  state_set CURRENT_RELEASE "$ts"
  log "render done: $out_file"
}
