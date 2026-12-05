# Raspberry Pi (Ubuntu Server, headless): the shared user environment plus
# what an SSH-only agent machine needs. Ubuntu keeps the OS; this is userland only.
{ lib, pkgs, ... }:

{
  imports = [ ../shared/home.nix ];

  targets.genericLinux.enable = true;  # Ubuntu, not NixOS
  programs.home-manager.enable = true; # provides the `home-manager` command

  # Identify the Pi even when its hostname matches the Mac, including in Rex.
  programs.starship.settings.character = {
    success_symbol = lib.mkForce "[🍓 Pi ❯](bold green)";
    error_symbol = lib.mkForce "[🍓 Pi ❯](bold red)";
  };

  # Per-project dev environments: a repo's flake/shell.nix loads on `cd`.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # Rex's personal server, as a systemd user service the Mac app connects to
  # over SSH. Lingering (enabled by init-nix.sh) keeps sessions alive after logout.
  services.rex.enable = true;
  # Turns off a reminder only. `rex terminfo setup`, run once by hand, adds the
  # ssh lines it's about to ~/.ssh/config; see docs/pi-setup.md.
  programs.rex.sshGuard = false;

  # Backup to Rex for keeping sessions alive across SSH disconnects.
  programs.tmux.enable = true;

  # Keep the Nix store from filling the SD card.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Agent harnesses aren't pinned: each rebuild runs the vendor installers,
  # which fetch the latest release. Claude Code also self-updates.
  home.sessionPath = [ "$HOME/.local/bin" ];
  home.activation.installHarnesses = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export PATH="${lib.makeBinPath [ pkgs.curl pkgs.gnutar pkgs.gzip pkgs.unzip ]}:$HOME/.local/bin:/usr/bin:/bin:$PATH"
    harness() {
      local name=$1 script=$2
      noteEcho "Installing latest $name"
      run bash -o pipefail -c "$script" \
        || warnEcho "Couldn't install $name (offline?). Continuing; the next rebuild retries."
    }
    harness claude   'curl -fsSL https://claude.ai/install.sh | bash'
    harness codex    'curl -fsSL https://chatgpt.com/codex/install.sh | CODEX_NON_INTERACTIVE=1 sh'
  '';
}
