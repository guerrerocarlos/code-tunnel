#!/usr/bin/env bash
set -euo pipefail

SERVICE_NAME="code-tunnel.service"

echo "Scanning local home directories for ${SERVICE_NAME}..." >&2

found=0

while IFS=: read -r user _ uid _ _ home shell; do
  [[ "${shell}" == "/usr/sbin/nologin" || "${shell}" == "/bin/false" ]] && continue
  (( uid < 1000 )) && continue
  [[ "${user}" == "nobody" ]] && continue
  [[ -z "${home}" || ! -d "${home}" ]] && continue

  service_path="${home}/.config/systemd/user/${SERVICE_NAME}"
  if [[ -e "${service_path}" ]]; then
    ((found++))
    if [[ -r "${service_path}" ]]; then
      echo "${user}: ${service_path}"
    else
      echo "${user}: ${service_path} (permission denied)"
    fi
  fi
done < <(getent passwd)

if [[ ${found} -eq 0 ]]; then
  echo "No ${SERVICE_NAME} files found under standard user homes." >&2
fi

echo >&2
if command -v loginctl >/dev/null 2>&1; then
  if LOGINCTL_USERS=$(loginctl list-users 2>/dev/null); then
    echo "loginctl list-users:" >&2
    echo "${LOGINCTL_USERS}" >&2
    echo >&2
    echo "Check linger state per user with: loginctl show-user <username>" >&2
  else
    echo "loginctl is present but cannot talk to systemd from this session. Run the command directly on the host." >&2
  fi
else
  echo "loginctl not found; skip linger inspection." >&2
fi
