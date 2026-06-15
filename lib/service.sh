#!/usr/bin/env bash
set -euo pipefail

service_exists() {
  is_linux && command -v systemctl >/dev/null 2>&1 && systemctl list-unit-files | grep -q '^sing-box.service'
}

service_detect_config_path() {
  # Best-effort parse from unit ExecStart.
  # Falls back to common distro path.
  local exec_line cfg
  exec_line="$(systemctl cat sing-box 2>/dev/null | grep -E '^ExecStart=' | head -n1 || true)"

  cfg="$(printf '%s' "$exec_line" | sed -n 's/.*[[:space:]]-c[[:space:]]\([^[:space:]]*\).*/\1/p')"
  if [[ -z "$cfg" ]]; then
    cfg="$(printf '%s' "$exec_line" | sed -n 's/.*[[:space:]]--config[=[:space:]]\([^[:space:]]*\).*/\1/p')"
  fi

  if [[ -n "$cfg" ]]; then
    echo "$cfg"
  else
    echo "/etc/sing-box/config.json"
  fi
}

service_apply_config() {
  local src="$1"
  [[ -f "$src" ]] || die "config source not found: $src"

  if ! service_exists; then
    warn "service apply skipped (no systemd sing-box service found)"
    return 0
  fi

  local dst
  dst="$(service_detect_config_path)"
  mkdir -p "$(dirname "$dst")"
  
  if [[ -f "$dst" ]]; then
    local backup="${dst}.backup.$(date +%Y%m%d-%H%M%S)"
    cp "$dst" "$backup"
    log "systemd: backed up existing config -> $backup"
  fi
  
  cp "$src" "$dst"
  log "systemd: config installed -> $dst"
}

service_restart() {
  if service_exists; then
    if ! systemctl enable --now sing-box; then
      die "failed to enable sing-box service"
    fi
    if ! systemctl restart sing-box; then
      die "failed to restart sing-box service"
    fi
    log "systemd: enabled+restarted sing-box"
    return 0
  fi
  warn "service restart skipped (no systemd sing-box service found)"
}

service_status() {
  if service_exists; then
    systemctl status sing-box --no-pager -l || true
    return 0
  fi
  echo "service: unmanaged in current environment"
}
