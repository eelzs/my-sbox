#!/usr/bin/env bash
set -euo pipefail

health_report() {
  state_load
  echo "sbctl_home: $SB_HOME"
  echo "profile: $SB_PROFILE"
  echo "active_config: $SB_ACTIVE_CONFIG"
  echo "enabled_protocols: ${ENABLED_PROTOCOLS:-}"
  echo "current_release: ${CURRENT_RELEASE:-<none>}"
  echo "cert_provider: ${CERT_PROVIDER:-unknown}"
  echo "cert_domain: ${CERT_DOMAIN:-unknown}"
  echo "core: $(core_version)"

  if [[ -f "$SB_ACTIVE_CONFIG" ]]; then
    echo "config_exists: yes"
  else
    echo "config_exists: no"
  fi
}
