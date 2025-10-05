#!/usr/bin/env bash
set -euo pipefail

SERVICE_NAME="code-tunnel.service"
SERVICE_PATH="${HOME}/.config/systemd/user/${SERVICE_NAME}"
DEFAULT_BINARY="${HOME}/code"

usage() {
  echo "Usage: $(basename "$0") [path-to-code-binary]" >&2
  echo "Optional: specify CODE_TUNNEL_BINARY env var." >&2
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

CODE_BINARY="${CODE_TUNNEL_BINARY:-${1:-$DEFAULT_BINARY}}"

if [[ ! -x "$CODE_BINARY" ]]; then
  echo "Error: expected executable VS Code CLI at '$CODE_BINARY'." >&2
  echo "Download the CLI and pass its path as the first argument or set CODE_TUNNEL_BINARY." >&2
  exit 1
fi

mkdir -p "${HOME}/.config/systemd/user"

cat <<UNIT >"${SERVICE_PATH}"
[Unit]
Description=VS Code CLI tunnel
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=${HOME}
ExecStart=${CODE_BINARY} tunnel --accept-server-license-terms
Restart=on-failure
RestartSec=10
Environment=HOME=${HOME}

[Install]
WantedBy=default.target
UNIT

echo "Created ${SERVICE_PATH}" >&2

reload_failed=false
enable_failed=false

if ! systemctl --user daemon-reload >/dev/null 2>&1; then
  reload_failed=true
  echo "Warning: systemctl --user daemon-reload failed. Is a user systemd session running?" >&2
fi

if ! systemctl --user enable --now "${SERVICE_NAME}" >/dev/null 2>&1; then
  enable_failed=true
  echo "Warning: could not enable/start ${SERVICE_NAME}. Run manually once your session has DBus/systemd user available." >&2
fi

echo
if [[ "$reload_failed" == false && "$enable_failed" == false ]]; then
  echo "${SERVICE_NAME} installed and started for user ${USER}." >&2
else
  echo "Service file installed. To finish manually run:" >&2
  echo "  systemctl --user daemon-reload" >&2
  echo "  systemctl --user enable --now ${SERVICE_NAME}" >&2
fi

echo
if command -v loginctl >/dev/null 2>&1; then
  if LOGINCTL_INFO=$(loginctl show-user "${USER}" 2>/dev/null); then
    if grep -q '^Linger=yes' <<<"${LOGINCTL_INFO}"; then
      echo "Linger already enabled for ${USER}." >&2
    else
      echo "Tip: enable lingering so the tunnel runs before login:" >&2
      echo "  sudo loginctl enable-linger ${USER}" >&2
    fi
  else
    echo "loginctl is available but cannot query the current user from this session. Run on the host if you need lingering." >&2
  fi
else
  echo "Tip: enable lingering (requires loginctl) so the tunnel starts pre-login." >&2
  echo "  sudo loginctl enable-linger ${USER}" >&2
fi
