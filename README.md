# TeX Live container

This repo provides a convenient way to install a container for LaTeX editing.
The container contains code-server and a full TeX Live installation.

## Installation on alpine linux
- Install `sudo`.
- Run `sh install.sh {{SERVICE_NAME}} {{PORT}} {{INSTALL_PATH}}`.
This installs two folders in `{{INSTALL_PATH}}`:
- `{{INSTALL_PATH}}/.config` contains the configuration for texman; including the password for code-server at `{{INSTALL_PATH}}/.config/password`.

This installs a service named `{{SERVICE_NAME}}` that manages the container.

## Usage
- Make sure that the service `{{SERVICE_NAME}}` is running. (`sudo rc-service {{SERVICE_NAME}} restart`)
- Open `https:127.0.0.1:{{PORT}}/?folder=/workdir/{{PROJECT_NAME}}` in your browser.

## Building
- Run `podman build -t {{tag}} .`.
- Login to docker.io: `podman login docker.io`.
- Push an image to hub.docker.com: `podman push {{tag}}`.

Installing the Latex-Workshop in the Dockerfile doesn't work atm, because we mount /root/.local/share/code-server/ instead of /root/.local/share/code-server/User which works (bug? permission issue?)

## Additional info

- After setting a new password at `{{INSTALL_PATH}}/.config/password` you need to create a new podman container, e.g. by running `sh {{INSTALL_PATH}}/.config/update_container.sh {{SERVICE_NAME}}`.
- You can easily modify this project to use `docker` in place of `podman`.