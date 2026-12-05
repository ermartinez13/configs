{ config, pkgs, configsLink, ... }:

let
  configs = "${config.home.homeDirectory}/${configsLink}";
  browserExtensions = [
    "nngceckbapebfimnlniiiahkandclblb"  # Bitwarden
    "fmkadmapgofadopljbjfkapdkoienihi"  # React Developer Tools
  ];
in

{
  # CLI tools, shell, prompt and shared dotfiles live in shared/home.nix;
  # this file only adds what's Mac-specific.
  imports = [ ./shared/home.nix ];

  home.packages = with pkgs; [
    # the font everything renders in
    nerd-fonts.hack
  ];
  fonts.fontconfig.enable = true;

  # Browsers come from Homebrew (package = null); this only installs extensions
  # from the Chrome Web Store on next launch.
  programs.brave = {
    enable = true;
    package = null;
    extensions = browserExtensions;
  };
  programs.google-chrome = {
    enable = true;
    package = null;
    extensions = browserExtensions;
  };

  # Edit-in-place: the real file stays in my repo, ~/.config just points at it.
  # Karabiner requires a directory symlink to watch atomic JSON replacements.
  # Its runtime files are ignored by home/.config/karabiner/.gitignore.
  home.file.".config/karabiner".source =
    config.lib.file.mkOutOfStoreSymlink "${configs}/home/.config/karabiner";
  # Rex saves shortcuts recorded in its Settings here; a directory link for the same reason.
  home.file."Library/Application Support/com.superlogical.rex/Shortcuts".source =
    config.lib.file.mkOutOfStoreSymlink "${configs}/home/Library/Application Support/com.superlogical.rex/Shortcuts";
  home.file.".config/rex/init.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${configs}/home/.config/rex/init.lua";
  home.file.".config/zed/keymap.json".source =
    config.lib.file.mkOutOfStoreSymlink "${configs}/home/.config/zed/keymap.json";
  # Claude Code restrictions; see docs/agent-security.md.
  home.file.".claude/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${configs}/home/.claude/settings.json";
}
