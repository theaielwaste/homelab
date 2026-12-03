#!/usr/bin/env bash
# Re-apply key-only SSH on Synology DSM 7.
#
# DSM updates can replace /etc/ssh/sshd_config and turn password login back on.
# This script edits that file, checks it with `sshd -t`, and restarts sshd only
# if the check passes. It does not open ports or change the DSM firewall.
#
# Cloning the homelab repo does not run this. See docs/ssh-hardening-dsm7.md.
#
# Usage:
#   sudo ./scripts/reapply-sshd-hardening.sh --check
#   sudo ./scripts/reapply-sshd-hardening.sh
#
# Environment:
#   SSHD_CONFIG              File to read and write (default /etc/ssh/sshd_config)
#   SSHD_BIN                 sshd binary (default sshd)
#   HOMES_ROOT               User homes (default /var/services/homes)
#   I_CONFIRMED_KEY_LOGIN=1  Skip the authorized_keys search after a tested login
#   SKIP_RESTART=1           Leave sshd running after a successful sshd -t

set -euo pipefail

SSHD_CONFIG="${SSHD_CONFIG:-/etc/ssh/sshd_config}"
SSHD_BIN="${SSHD_BIN:-sshd}"
HOMES_ROOT="${HOMES_ROOT:-/var/services/homes}"

usage() {
  echo "Usage: sudo $0 [--check]" >&2
  echo "See docs/ssh-hardening-dsm7.md" >&2
}

mode="apply"
if [[ $# -gt 1 ]]; then
  usage
  exit 1
fi
if [[ $# -eq 1 ]]; then
  case "$1" in
    --check) mode="check" ;;
    -h|--help) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
fi

if [[ "$mode" == "apply" && "$(id -u)" -ne 0 && "$SSHD_CONFIG" == "/etc/ssh/sshd_config" ]]; then
  echo "Run as root so sshd can be restarted: sudo $0" >&2
  exit 1
fi

if [[ ! -f "$SSHD_CONFIG" ]]; then
  echo "sshd config not found: $SSHD_CONFIG" >&2
  exit 1
fi

# Print one effective keyword from `sshd -T` output, or empty if the build has no such keyword.
effective_value() {
  local dump="$1"
  local key="$2"
  awk -v key="$key" 'BEGIN { IGNORECASE = 1 } $1 == key { print $2; exit }' <<<"$dump"
}

dump_effective() {
  "$SSHD_BIN" -T -f "$SSHD_CONFIG"
}

check_config() {
  local dump value failed=0
  dump="$(dump_effective)"

  report() {
    local key="$1"
    local want="$2"
    local required="$3"
    value="$(effective_value "$dump" "$key")"
    if [[ -z "$value" ]]; then
      if [[ "$required" == "yes" ]]; then
        echo "MISSING $key" >&2
        failed=1
      else
        echo "$key not supported by this sshd"
      fi
      return
    fi
    echo "$key $value"
    if [[ "$value" != "$want" ]]; then
      echo "expected $key $want" >&2
      failed=1
    fi
  }

  report passwordauthentication no yes
  report pubkeyauthentication yes yes
  report permitrootlogin no yes
  report kbdinteractiveauthentication no no
  report challengeresponseauthentication no no

  if [[ "$failed" -ne 0 ]]; then
    return 1
  fi
}

# Replace every active directive, or append it if it was only commented out.
# OpenSSH keeps the first value it sees, so appending after a live line would do nothing.
set_directive() {
  local key="$1"
  local value="$2"
  local file="$3"
  local tmp
  tmp="$(mktemp)"
  awk -v key="$key" -v value="$value" '
    BEGIN { found = 0 }
    {
      first = $1
      gsub(/^[[:space:]]+/, "", first)
      if (tolower(first) == tolower(key)) {
        print key " " value
        found = 1
        next
      }
      print
    }
    END {
      if (!found) print key " " value
    }
  ' "$file" >"$tmp"
  mv "$tmp" "$file"
}

remove_directive() {
  local key="$1"
  local file="$2"
  local tmp
  tmp="$(mktemp)"
  awk -v key="$key" '
    {
      first = $1
      gsub(/^[[:space:]]+/, "", first)
      if (tolower(first) == tolower(key)) next
      print
    }
  ' "$file" >"$tmp"
  mv "$tmp" "$file"
}

apply_directives() {
  local file="$1"
  set_directive PubkeyAuthentication yes "$file"
  set_directive PasswordAuthentication no "$file"
  set_directive KbdInteractiveAuthentication no "$file"
  set_directive ChallengeResponseAuthentication no "$file"
  set_directive PermitRootLogin no "$file"
}

require_a_key() {
  local path
  local keys=()
  shopt -s nullglob
  keys=("$HOMES_ROOT"/*/.ssh/authorized_keys)
  shopt -u nullglob
  for path in "${keys[@]}"; do
    if [[ -f "$path" ]] && grep -Eq 'ssh-(ed25519|rsa)|ecdsa-sha2-|sk-ssh-' "$path"; then
      return 0
    fi
  done
  return 1
}

if [[ "$mode" == "check" ]]; then
  check_config || exit 1
  exit 0
fi

if [[ "${I_CONFIRMED_KEY_LOGIN:-}" == "1" ]]; then
  echo "I_CONFIRMED_KEY_LOGIN=1: skipping the authorized_keys search."
elif ! require_a_key; then
  echo "No SSH public key found under ${HOMES_ROOT}/*/.ssh/authorized_keys." >&2
  echo "Install a key and log in with it from a second session before disabling passwords." >&2
  echo "If that login already worked and homes live somewhere else, re-run with I_CONFIRMED_KEY_LOGIN=1." >&2
  exit 1
fi

backup="${SSHD_CONFIG}.bak.$(date +%Y%m%d%H%M%S)"
cp -a "$SSHD_CONFIG" "$backup"
echo "Backed up to $backup"

apply_directives "$SSHD_CONFIG"

err="$(mktemp)"
validate() {
  if "$SSHD_BIN" -t -f "$SSHD_CONFIG" 2>"$err"; then
    return 0
  fi
  return 1
}

if ! validate; then
  if grep -qi 'ChallengeResponseAuthentication' "$err"; then
    echo "This sshd rejected ChallengeResponseAuthentication. Removing that line and testing again."
    remove_directive ChallengeResponseAuthentication "$SSHD_CONFIG"
    if ! validate; then
      echo "sshd -t failed. Restoring $backup" >&2
      cat "$err" >&2
      cp -a "$backup" "$SSHD_CONFIG"
      rm -f "$err"
      exit 1
    fi
  else
    echo "sshd -t failed. Restoring $backup" >&2
    cat "$err" >&2
    cp -a "$backup" "$SSHD_CONFIG"
    rm -f "$err"
    exit 1
  fi
fi
rm -f "$err"

echo "sshd -t accepted $SSHD_CONFIG"

if [[ "${SKIP_RESTART:-}" == "1" ]]; then
  echo "SKIP_RESTART=1: sshd was not restarted. Effective config:"
  check_config || exit 1
  exit 0
fi

if command -v systemctl >/dev/null 2>&1 && systemctl cat sshd >/dev/null 2>&1; then
  systemctl restart sshd
elif command -v synosystemctl >/dev/null 2>&1; then
  synosystemctl restart sshd
else
  echo "Config is updated, but sshd was not restarted (no sshd unit found)." >&2
  echo "Restart SSH from DSM: Control Panel → Terminal & SNMP, or confirm the unit name." >&2
  exit 1
fi

echo "sshd restarted. Test from a new terminal before closing this session:"
echo "  ssh -o PreferredAuthentications=publickey -o PasswordAuthentication=no USER@NAS"
