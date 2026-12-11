#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
for command in uname df; do
    if [[ "$command" == uname ]]; then
        printf '#!/bin/bash\nprintf "%%s\\n" "${TEST_ARCH:-aarch64}"\n' > "$tmp/$command"
    else
        printf '#!/bin/bash\nprintf "Filesystem 1024-blocks Used Available Capacity Mounted on\\nmock 1 1 %%s 1%%%% /data\\n" "${TEST_STORAGE:-4096000}"\n' > "$tmp/$command"
    fi
    chmod +x "$tmp/$command"
done
for file in install.sh nous_agent.sh scripts/preflight.sh; do bash -n "$root/$file"; done
export PATH="$tmp:$PATH"
export PREFIX=/data/data/com.termux/files/usr
bash "$root/scripts/preflight.sh" | grep -q '4000 MiB available'
if TEST_STORAGE=123 bash "$root/scripts/preflight.sh"; then exit 1; fi
if TEST_STORAGE=unknown bash "$root/scripts/preflight.sh"; then exit 1; fi
if TEST_ARCH=armv7l bash "$root/scripts/preflight.sh"; then exit 1; fi
if PREFIX=/usr bash "$root/scripts/preflight.sh"; then exit 1; fi
printf '%s\n' '5 preflight checks passed'
