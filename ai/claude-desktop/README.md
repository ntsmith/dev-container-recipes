# Claude Desktop Sandbox

Runs the official Claude Desktop app inside a dev container, displayed over noVNC so it's usable without any host-side GUI passthrough.

## Usage

1. Open this folder in VS Code and choose **"Reopen in Container"**.
2. Once the container is running, open a browser to [http://localhost:6080](http://localhost:6080).
3. Enter the VNC password: `vscode` (set via the `desktop-lite` feature's `password` option in `devcontainer.json`).
4. Right-click anywhere on the desktop to open the application menu, then choose **Claude Desktop** to launch the app, or **Terminal** to get a shell (runs `xterm`).

Claude Desktop's settings/session data persist across rebuilds in the `claude-desktop-config` Docker volume, so you won't need to sign in again after a rebuild.

## Notes

- The desktop environment is a minimal Fluxbox window manager via the `desktop-lite` feature — there's no taskbar or app launcher beyond the right-click menu.
- The feature's default menu wires "Terminal" to `tilix`, which fails to launch in this container because it needs a D-Bus session that isn't running here. This recipe overrides that menu entry to use `xterm` instead, and adds a direct "Claude Desktop" entry so you don't need a terminal just to start the app.
