#!/usr/bin/env bash
# Read-only compatibility hint. Deliberately independent of the installers.
set -euo pipefail

if [[ "${1:-}" == --help && "$#" -eq 1 ]]; then
    printf '%s\n' 'Usage: bash scripts/preflight.sh' 'Checks Termux, CPU architecture and available storage without installing.'
    exit 0
fi
if [[ "$#" -ne 0 ]]; then
    printf '%s\n' 'Usage: bash scripts/preflight.sh' >&2
    exit 2
fi
case "${PREFIX:-}" in
    */com.termux/files/usr) ;;
    *) printf '%s\n' 'Run this from the Termux shell, not desktop Linux or Ubuntu proot.' >&2; exit 1 ;;
esac
arch=$(uname -m)
case "$arch" in
    aarch64|arm64|x86_64) ;;
    *) printf '64-bit architecture not confirmed: %s\n' "$arch" >&2; exit 1 ;;
esac
if ! available=$(LC_ALL=C df -Pk -- "$PREFIX" 2>/dev/null | awk 'NR == 2 { print $4 }'); then
    available=
fi
if [[ ! "$available" =~ ^[0-9]{1,16}$ ]]; then
    printf '%s\n' 'Available storage could not be measured.' >&2
    exit 1
fi
if (( 10#$available < 3000 * 1024 )); then
    printf 'Available storage: %d KiB; at least 3000 MiB recommended.\n' "$available" >&2
    exit 1
fi
printf 'Local preflight passed: %s, %d MiB available. No installation performed.\n' "$arch" "$((10#$available / 1024))"
