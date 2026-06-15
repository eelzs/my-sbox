#!/usr/bin/env bash
set -euo pipefail

SBCTL_VERSION="0.2.0"

sbctl_now() { date '+%Y-%m-%d %H:%M:%S'; }
log() { printf '[%s] %s\n' "$(sbctl_now)" "$*"; }
warn() { printf '[%s] [WARN] %s\n' "$(sbctl_now)" "$*" >&2; }
die() { printf '[%s] [ERROR] %s\n' "$(sbctl_now)" "$*" >&2; exit 1; }

is_macos() { [[ "$(uname -s)" == "Darwin" ]]; }
is_linux() { [[ "$(uname -s)" == "Linux" ]]; }
is_root() { [[ "${EUID:-$(id -u)}" -eq 0 ]]; }

init_paths() {
  if [[ -n "${SBCTL_HOME:-}" ]]; then
    SB_HOME="$SBCTL_HOME"
  else
    if is_root; then
      SB_HOME="/etc/my-sbox"
    else
      SB_HOME="${HOME}/.config/my-sbox"
    fi
  fi

  SB_STATE_DIR="$SB_HOME/state"
  SB_RELEASES_DIR="$SB_HOME/releases"
  SB_CERTS_DIR="$SB_HOME/certs"
  SB_PROFILE="$SB_HOME/profile.env"
  SB_STATE_FILE="$SB_STATE_DIR/state.env"
  SB_ACTIVE_CONFIG="$SB_HOME/sing-box.json"

  mkdir -p "$SB_HOME" "$SB_STATE_DIR" "$SB_RELEASES_DIR" "$SB_CERTS_DIR" || {
    die "failed to create directories under $SB_HOME"
  }
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "missing command: $1"
}

core_version() {
  if command -v sing-box >/dev/null 2>&1; then
    sing-box version | head -n1
  else
    echo "sing-box: not installed"
  fi
}

validate_env_file() {
  local file="$1"
  [[ -f "$file" ]] || return 0

  local line_no=0 line
  while IFS= read -r line || [[ -n "$line" ]]; do
    line_no=$((line_no + 1))
    [[ -z "$line" ]] && continue
    [[ "$line" =~ ^[[:space:]]*# ]] && continue

    if [[ ! "$line" =~ ^[A-Za-z_][A-Za-z0-9_]*=.*$ ]]; then
      die "invalid env line at ${file}:${line_no}: $line"
    fi
  done <"$file"
  return 0
}

ensure_not_placeholder() {
  local key="$1" value="$2"
  [[ -n "$value" ]] || die "$key is empty"
  if [[ "$value" == replace_with_* ]]; then
    die "$key still uses placeholder: $value"
  fi
  return 0
}
