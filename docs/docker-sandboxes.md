# Docker Sandboxes

Docker Sandboxes uses the standalone `sbx` command. Installation differs between the Mac and Pi; authentication stays local to each machine.

## Mac

The `docker/tap/sbx` Homebrew cask (including its trust setting) and Docker Desktop are declared in `configuration.nix`. Apply them with the normal Mac rebuild, then sign in:

```sh
./rebuild-nix.sh
sbx login
```

## Pi

Run the installer from the checkout on the Pi:

```sh
./rpi/install-sbx.sh
```

This adds Docker's signed Ubuntu apt source if missing, installs `docker-sbx` without recommends, checks for `/dev/kvm`, and adds the user to `kvm` if needed. Re-run it to upgrade. If group membership changed, reconnect over SSH and restart the Rex server (`systemctl --user restart rex`, which ends its sessions) or start a new tmux server before using sbx.

Then sign in and smoke-test:

```sh
sbx login
sbx create --name pi-smoke --cpus 2 --memory 4g shell
sbx exec pi-smoke -- uname -m
sbx stop pi-smoke
sbx rm pi-smoke
```

A missing `/dev/kvm` prevents sandboxes from starting on that kernel even if package installation succeeded.
