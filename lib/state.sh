#!/usr/bin/env bash
set -euo pipefail

state_default() {
  cat <<'EOF'
ENABLED_PROTOCOLS=vless-reality,vmess-ws-tls,hysteria2
CURRENT_RELEASE=
CERT_PROVIDER=self
CERT_DOMAIN=localhost
EOF
}

state_init() {
  if [[ ! -f "$SB_STATE_FILE" ]]; then
    state_default >"$SB_STATE_FILE"
  fi
}

state_load() {
  state_init
  # shellcheck disable=SC1090
  source "$SB_STATE_FILE"
}

state_set() {
  local key="$1" value="$2"
  state_init
  if grep -q "^${key}=" "$SB_STATE_FILE"; then
    sed -i.bak "s#^${key}=.*#${key}=${value}#" "$SB_STATE_FILE" && rm -f "$SB_STATE_FILE.bak"
  else
    printf '%s=%s\n' "$key" "$value" >>"$SB_STATE_FILE"
  fi
}
