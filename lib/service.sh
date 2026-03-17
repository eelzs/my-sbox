#!/usr/bin/env bash
set -euo pipefail

service_restart() {
  if is_linux && command -v systemctl >/dev/null 2>&1; then
    if systemctl list-unit-files | grep -q '^sing-box.service'; then
      systemctl restart sing-box
      log "systemd: restarted sing-box"
      return 0
    fi
  fi
  warn "service restart skipped (no systemd sing-box service found)"
}

service_status() {
  if is_linux && command -v systemctl >/dev/null 2>&1; then
    if systemctl list-unit-files | grep -q '^sing-box.service'; then
      systemctl status sing-box --no-pager -l || true
      return 0
    fi
  fi
  echo "service: unmanaged in current environment"
}
