# Linked config files

This is the one place that explains how files in this repo are linked into place on each machine. The config files point here instead of repeating it.

## Goal

Edit an app's config in the repo and have the app use it straight away, without a rebuild. Git then shows every change, including ones an app makes through its own settings. Only files you write belong in Git, not the sessions, caches or credentials apps keep beside them.

## How it works

1. **Each rebuild script links the checkout to a fixed path:** `~/configs` on the Mac (`rebuild-nix.sh`) and `~/nix-configs` on the Pi (`rpi/rebuild.sh`). The Pi uses a different name because it may already have an unrelated `~/configs` folder. If something other than the checkout is already at that path, the script stops rather than replace it. An existing link is updated.
2. **`flake.nix` passes that path to the configs** as `macConfigsLink` / `piConfigsLink`, which `home.nix` and `shared/home.nix` receive as `configsLink`. The path in `flake.nix` must match `CONFIGS` in that machine's rebuild script. Nothing checks this for you.
3. **Files under `home/` are linked with `mkOutOfStoreSymlink`.** The link ends at the file in your checkout, not at a copy, so edits take effect without a rebuild. The app may still need to reload its config. Adding or removing a link does need a rebuild.

## Linking a file or a whole folder

**Link the single file by default.** Many apps keep session state, caches or backups in the same folder as their config, and those shouldn't end up in the repo.

**Link the whole folder** in either of these cases:

- **The folder holds only files you wrote,** like Neovim's `home/.config/nvim`.
- **The app saves by replacing its file.** It writes a new copy and swaps it in, which turns a file link back into an ordinary file, and the repo stops seeing changes. With the folder linked, the swap happens inside the repo.

The folders linked for the second reason:

| Folder | Why |
| --- | --- |
| `~/.config/karabiner` | Karabiner saves `karabiner.json` by replacing it and watches its folder for that, so it needs the real folder to detect changes. |
| `~/Library/Application Support/com.superlogical.rex/Shortcuts` | Rex saves shortcuts recorded in its Settings to `shortcuts.json`. Linking the folder means those saves land in the repo. **Not yet confirmed:** change a shortcut in Rex, then check `git status` shows `shortcuts.json` changed. |

These folders get an allowlist `.gitignore`: it ignores everything, then lets back in only the config file and the `.gitignore` itself. Whatever else the app writes there stays out of Git. Ignore rules make an accidental commit less likely but don't make one impossible, so still review the diff.

## Rebuilds and files already in the way

- **Mac:** if an ordinary file or folder sits where a link should go, the rebuild stops. Move it aside (or delete it once its contents are in the repo), then rebuild.
- **Pi:** the rebuild renames what's in the way with a `.backup` ending and carries on, because a fresh Ubuntu account comes with default dotfiles.

## Not linked

- **App preferences** set through `system.defaults` in `configuration.nix`, such as Rex's Settings choices, are written by each rebuild. A change made only in the app is undone on the next rebuild.
- **Codex's system config** is copied to `/etc/codex/config.toml`, so edits need a rebuild. See [Agent security](agent-security.md).
- **Neovim's Markdown parsers** are linked from Nix's own store, not from the repo.
