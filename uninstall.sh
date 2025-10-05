#!/usr/bin/env bash
set -euo pipefail

SERVICE_NAME="code-tunnel.service"
SERVICE_PATH="${HOME}/.config/systemd/user/${SERVICE_NAME}"

if [[ ! -f "${SERVICE_PATH}" ]]; then
  echo "No ${SERVICE_NAME} found at ${SERVICE_PATH}. Nothing to remove." >&2
else
  if ! systemctl --user disable --now "${SERVICE_NAME}" >/dev/null 2>&1; then
    echo "Warning: failed to disable/stop ${SERVICE_NAME}. It may not have been running." >&2
  else
    echo "Disabled ${SERVICE_NAME}." >&2
  fi

  rm -f "${SERVICE_PATH}"
  echo "Removed ${SERVICE_PATH}." >&2

  # Clean up empty directory so residuals don't linger.
  rmdir --ignore-fail-on-non-empty "${HOME}/.config/systemd/user" 2>/dev/null || true
fi

echo "If lingering was enabled and you no longer need background services, disable it with:" >&2
echo "  sudo loginctl disable-linger ${USER}" >&2
