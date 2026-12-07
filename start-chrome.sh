#!/usr/bin/env bash
set -euo pipefail

chrome_args=(
  --no-first-run
  --disable-gpu
  --disable-dev-shm-usage
  --remote-debugging-port=9222
)

# CHROMIUM_NO_SANDBOX=1 starts Chromium without its own sandbox: that sandbox needs
# kernel features a default Docker container does not allow (a container started
# with SYS_ADMIN and seccomp=unconfined keeps it, so leave the switch unset there).
if [[ "${CHROMIUM_NO_SANDBOX:-}" == "1" ]]; then
  chrome_args=(--no-sandbox "${chrome_args[@]}")
fi

exec /usr/bin/chromium "${chrome_args[@]}"
