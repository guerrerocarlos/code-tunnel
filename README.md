# Code Tunnel Automation

Scripts in this folder install, inspect, and remove a systemd user service that runs the VS Code CLI tunnel (`code tunnel`). The service is created under `~/.config/systemd/user/code-tunnel.service` so it starts automatically for the current user once their systemd user session (or linger) is active.

## Prerequisites
- Download the VS Code CLI binary (example commands):
  ```bash
  curl -Lk 'https://code.visualstudio.com/sha/download?build=stable&os=cli-alpine-x64' --output vscode_cli.tar.gz
  tar -xf vscode_cli.tar.gz
  # The executable is named `code` in the extraction directory.
  ```
- Place the `code` executable somewhere readable/executable by the user (for example `~/code` or `/usr/local/bin/code`).

## Install for the current user
```bash
cd code-tunnel
./install.sh /path/to/code
```
- Omit the argument if the binary lives at `~/code`, or set `CODE_TUNNEL_BINARY=/custom/path ./install.sh`.
- The script writes the unit file, tries to run `systemctl --user daemon-reload` and enable/start the service. If the user session lacks a systemd/DBus bus (common over SSH), run the printed `systemctl` commands manually once you log into a graphical or lingering session.
- To have the tunnel start without an interactive login, enable lingering: `sudo loginctl enable-linger <username>`.

Check status at any time:
```bash
systemctl --user status code-tunnel.service
```

## Detect existing setups
Use `check.sh` to see which user home directories already contain the service file:
```bash
./check.sh
```
Run it as `root` if you need to inspect other users whose home directories are not readable by the current account. The script also reports whether `loginctl` is accessible from the current session and reminds you how to inspect linger state on the host.

## Uninstall for the current user
```bash
./uninstall.sh
```
This stops/disable the service, removes `~/.config/systemd/user/code-tunnel.service`, and reminds you how to disable lingering if desired.

## Recreating for new users
1. Copy the `code` binary (or download and extract it) into the new user account.
2. Copy this `code-tunnel` folder into the home directory.
3. Switch to the new account and run `code-tunnel/install.sh` (passing the binary path if not `~/code`).
4. Enable lingering for the account if you want the tunnel up before login: `sudo loginctl enable-linger <username>`.
