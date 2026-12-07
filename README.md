# Docker Browser Test Environment

This repository contains a Docker setup for a browser environment with VNC access, optimized for multi-architecture builds.

## Features
- Canonical's official minimal Ubuntu 24.04 LTS OCI base with XFCE4 desktop environment
- Chromium browser pre-installed and configured
- Python 3.13 developer runtime, Supervisor 4.3.0, GitHub CLI, Node.js 22, and Yarn
- TigerVNC (`Xvnc`) server for remote desktop access
- Screen lock/screensaver disabled for uninterrupted operation
- No OS keyring: nothing blocks unattended use on a "Choose password for new keyring" dialog
- Multi-architecture support (AMD64 and ARM64)
- Optional `zh` locale tag with Chinese fonts installed and fcitx5 enabled (English keyboard stays default; toggle Chinese with `Ctrl+Space`).

### Python and service runtime ownership

The public `python3` and `python` commands resolve through `/usr/local/bin` to
Python 3.13. Ubuntu Noble's distribution-owned `/usr/bin/python3` remains on
Python 3.12 for operating-system tools and is not replaced. Supervisor 4.3.0,
websockify, and `uv` share the isolated Python 3.13 environment at
`/opt/browser-tools`, with stable commands exposed through `/usr/local/bin`.

### No OS keyring

Containers from this image are operated by agents, so nothing may wait on an
interactive keyring dialog.

- The image ships no Secret Service (`org.freedesktop.secrets`) provider:
  `gnome-keyring` and `libpam-gnome-keyring`, which Ubuntu 24.04 desktop extras
  pull in only as apt Recommends, are purged during the build (this also removes
  `evolution-data-server`, which hard-depends on `gnome-keyring`).
- Every Chromium launch (Supervisor autostart, `xdg-open`, desktop menu) goes
  through `/usr/bin/chromium`, which sources
  `/etc/chromium.d/autobyteus-password-store` and adds
  `--password-store=basic`. Chromium therefore never uses an OS keyring, even if
  one is installed later.
- Chromium protects cookies and saved passwords with its built-in key, which is
  obfuscation rather than encryption. Treat the Chromium profile volume
  (`/home/vncuser/.config/chromium`) as sensitive data.
- Tools that try the system keyring (for example `gh`, Git credential helpers,
  or Python `keyring`) fail immediately with "not provided by any .service
  files" and fall back to their own file-based storage.
- Upgrading from 1.4.0: in containers where someone typed a password into the
  keyring dialog, Chromium cookies encrypted with that keyring are no longer
  readable, so affected sites need one re-login. The profile volume is
  otherwise kept as is.
- Downstream images built on this image must not re-configure Chromium's
  password store (`--password-store` or `/etc/chromium.d`).

## Prerequisites

This project uses Docker BuildX to create images that run on both Intel/AMD (amd64) and Apple Silicon (arm64) architectures.

- **Docker with BuildX**: Ensure you have a recent version of Docker installed. Docker Desktop (Mac/Windows) includes BuildX by default. On Linux, you may need to install or enable it separately.

## Building the Image

The included `build-multi-arch.sh` script automates the build process and can now produce both the default (English) image and a `zh` variant with Chinese fonts/input pre-configured.

1.  **Set the Version**: Before building, update the `VERSION` file in this directory with the desired semantic version (e.g., `1.2.0`). This file is the single source of truth for versioning.

2.  **Run the Build Script**: The script will automatically read the `VERSION` file and tag the image accordingly.

    **For Local Development (Default):**
    Running the script without any flags will build the image for your machine's architecture and load it directly into your local Docker daemon.
    ```bash
    # Build for your local architecture and load into Docker
    ./build-multi-arch.sh
    ```
    The image will then be available in `docker images`.

    **For Publishing:**
    To build the multi-architecture image and push it to Docker Hub, use the `--push` flag. This requires you to be logged in via `docker login` first.
    ```bash
    # Build for all supported architectures and push to Docker Hub
    ./build-multi-arch.sh --push
    ```

    **Other Options:**
    ```bash
    # Perform a clean build with no cache
    ./build-multi-arch.sh --no-cache
    ```

### Building the Chinese (`zh`) Variant

Pass `--variant zh` to the build script to install Chinese fonts, locales, and fcitx5. The script automatically tags the result as `autobyteus/chrome-vnc:<version>-zh` and `autobyteus/chrome-vnc:zh`.

```bash
# Build the zh variant for your local architecture and load it into Docker
./build-multi-arch.sh --variant zh

# Build multi-arch zh images and push them
./build-multi-arch.sh --variant zh --push
```

Inside the zh image, English remains the default input method. Users can press `Ctrl+Space` (fcitx default) or click the fcitx tray icon to toggle Chinese Pinyin input and render Chinese websites with preinstalled fonts.

### First-Time BuildX Setup / Troubleshooting

The `build-multi-arch.sh` script attempts to create and use a dedicated BuildX builder named `multi-platform-builder`. If you encounter issues, you may need to run these setup commands manually.

1.  **Create a builder** (if it doesn't exist):
    ```bash
    docker buildx create --name multi-platform-builder --use
    ```

2.  **Enable QEMU for cross-platform emulation** (required for first-time setup):
    ```bash
    docker run --privileged --rm tonistiigi/binfmt --install all
    ```

### Verifying the Multi-Architecture Build

After pushing an image, you can verify that it supports multiple architectures with the following command:

```bash
docker buildx imagetools inspect autobyteus/chrome-vnc:latest
```
The output should list both `linux/amd64` and `linux/arm64` under "Manifests".

## Running a Standalone Container

After building the image locally or pulling it from Docker Hub, you can easily start a standalone container for direct use or testing.

1.  **Use the Run Script:** The included `run-container.sh` script is the recommended way to start the container. It will automatically use your locally built image or pull from Docker Hub if a local version isn't found.
    ```bash
    ./run-container.sh
    ```

2.  **Accessing the Container:** Once started, you can access the container's desktop environment:
    *   **VNC (TigerVNC/Xvnc):** Connect your VNC client to `localhost:5900` (or your custom port). No password is required.
    *   **Chrome Debugging:** The browser's remote debugging port is available at `localhost:9223` (or your custom port).
    *   **Chinese Input (zh tag only):** fcitx5 autostarts in the panel; press `Ctrl+Space` to toggle between the default English keyboard and Chinese Pinyin, or click the fcitx icon to pick another layout.

    The browser profile is persisted in a Docker volume mounted at `/home/vncuser/.config/chromium`. This keeps Chromium cookies, local storage, preferences, and other profile state across container removal/recreation through the provided run script and Compose files.

3.  **Customization and Troubleshooting:**

    **Screen Resolution:**
    The default screen resolution is `1920x1080x24`. You can override this using the `--resolution` flag. The format is `WIDTHxHEIGHTxDEPTH`.
    ```bash
    # Run with a custom resolution of 1366x768
    ./run-container.sh --resolution 1366x768x24
    ```

    **Port Conflicts:**
    If you get a "port is already allocated" error, you can specify different host ports using flags:
    ```bash
    # Run VNC on host port 5902 and the debug port on 9224
    ./run-container.sh --vnc-port 5902 --debug-port 9224
    ```

    **Other Customizations:**
    You can also specify a custom tag or container name:
    ```bash
    # Run a specific version and give the container a custom name
    ./run-container.sh --tag 1.2.0 --name my-custom-container

    # Use a specific persistent Chromium profile volume
    ./run-container.sh --name my-custom-container --profile-volume my-custom-container-chromium-profile

    # Run the Chinese-enabled image (built or pulled as autobyteus/chrome-vnc:zh)
    ./run-container.sh --tag zh
    ```

    **Chromium's own sandbox:**
    Chromium's sandbox needs kernel features a default Docker container does not allow, so in such a container
    Chromium does not start. Either start the container with `--cap-add SYS_ADMIN --security-opt seccomp=unconfined`
    (Chromium keeps its sandbox), or set `CHROMIUM_NO_SANDBOX=1` to start Chromium with `--no-sandbox` (the container
    is then the only wall around the browser).
    ```bash
    docker run -d -e CHROMIUM_NO_SANDBOX=1 -p 127.0.0.1:5900:5900 autobyteus/chrome-vnc:latest
    ```

    Google can still require password or two-factor re-authentication for account-security reasons. The persistent volume prevents local profile loss; it does not override Google's session policy.

    Downstream images based on this image should also mount `/home/vncuser/.config/chromium` to persistent storage in their own `docker run` or Compose entry points.

## Reliable Recovery After Host/Daemon Restart

If a container is stopped abruptly (power loss, daemon crash), VNC can fail to come back with:

```text
Server is already active for display 99
```

Root cause is usually stale X lock/socket files:
- `/tmp/.X99-lock`
- `/tmp/.X11-unix/X99`

This image now starts TigerVNC via `/usr/local/bin/start-vnc.sh`, which removes stale lock/socket files when they are not owned by a live X server process.

For already-running older containers (built before this fix), recover manually:

```bash
docker exec <container> sh -lc 'rm -f /tmp/.X99-lock /tmp/.X11-unix/X99 && supervisorctl restart tigervnc xfce chrome copyq'
```

To make recovery permanent, rebuild/pull the updated image and recreate containers.

The X socket directory `/tmp/.X11-unix` is kept `root:root` with mode 1777, the
X convention. The image is built that way, and `/entrypoint.sh` sets it again at
every container start. A root X server started inside the container (for
example `xvfb-run` or another `Xvnc`, as agents do for their own tests) takes
the directory over as root. It no longer stops the desktop: `start-vnc.sh`
changes the directory's mode only when `vncuser` owns it. Otherwise it only
checks that the directory is world-writable and sticky, and when it is not,
exits with a message naming the directory's owner and mode.

On images before `1.4.2`, such a takeover made TigerVNC fail with
`chmod: changing permissions of '/tmp/.X11-unix': Operation not permitted`.
That happened after a container restart and after a Supervisor restart of Xvnc
alike, and the desktop programs ended `FATAL`. Recover such a running container
manually:

```bash
docker exec <container> sh -c 'chown vncuser:vncuser /tmp/.X11-unix && chmod 1777 /tmp/.X11-unix && supervisorctl restart tigervnc xfce chrome copyq'
```

This command gives the directory back to `vncuser` because the launcher in
those images needs to own it. Upgrade to `1.4.2` (and, for AutoByteus server
nodes, a server image rebuilt on it) to make the recovery permanent.

Chromium can also leave profile lock files behind when a container is removed
and recreated while reusing the persistent profile volume. Current images clear
known stale Chromium lock artifacts during `/entrypoint.sh` startup before
Supervisor launches Chromium. The cleanup preserves the locks when they appear
to belong to a live Chromium/Chrome process in the current container, and it
does not delete browser profile data.

For already-running older containers that fail with "The profile appears to be
in use", recover manually:

```bash
docker exec <container> sh -lc 'rm -f /home/vncuser/.config/chromium/SingletonLock /home/vncuser/.config/chromium/SingletonSocket /home/vncuser/.config/chromium/SingletonCookie /home/vncuser/.config/chromium/Default/LOCK /home/vncuser/.config/chromium/Default/.org.chromium.Chromium.* && supervisorctl restart chrome'
```
