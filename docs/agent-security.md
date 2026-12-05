# Agent security

This is the one place that explains how Claude Code and Codex are restricted on the Mac. The config files point here instead of repeating it.

## Goal

Keep coding agents out of one folder that holds sensitive personal files, iCloud Drive:

```
/Users/main/Library/Mobile Documents/com~apple~CloudDocs
```

Apart from that folder, agents keep their tools' normal access to the machine. The aim is not to lock agents down; it's to put that one folder out of reach.

## The approach

Each tool gets the same three things, using its own built-in controls:

1. **Run shell commands in the tool's sandbox.** The sandbox is enforced by macOS, so it applies to whatever program the agent runs, not just commands the tool recognises.
2. **Block iCloud Drive inside that sandbox.**
3. **Remove the way out.** Both tools can normally offer to rerun a blocked command outside the sandbox, which would get around the block with one approval. That option is turned off.

Nothing else is changed from each tool's defaults.

The record of other options weighed at the time was lost. This document describes the setup as it is now and why each part is needed.

## Claude Code

**File:** `home/.claude/settings.json`, linked to `~/.claude/settings.json` by `home.nix`. It's Mac-only because it names `/Users/main` paths. JSON allows no comments, so this document is its explanation.

| Setting | What it does |
| --- | --- |
| `sandbox.enabled: true` | Runs shell commands in the sandbox. |
| `sandbox.filesystem.denyRead` | Stops sandboxed commands reading iCloud Drive. |
| `sandbox.allowUnsandboxedCommands: false` | Claude can't rerun a blocked command outside the sandbox. A blocked command just fails. |
| `sandbox.failIfUnavailable: true` | If the sandbox can't start, Claude Code exits instead of quietly running commands without it. |
| `permissions.deny`: `Read(//…/**)`, `Edit(//…/**)` | Blocks Claude's own file tools (Read, Edit, Write, Grep, Glob) from the folder. The leading `//` means an absolute path. |

**Why both a sandbox rule and a deny rule:** the sandbox only covers shell commands. Claude's file tools run outside it and follow permission rules instead, so the folder needs blocking in both places.

## Codex

**File:** `etc/codex/config.toml`, installed as `/etc/codex/config.toml` by `configuration.nix`. Rebuild after editing it.

**Why the system file:** the Codex apps write their own settings to `~/.codex/config.toml`, so that file stays theirs. The system file ranks *below* it, though. If any of the keys below also appear in `~/.codex/config.toml`, those values win and can quietly undo this setup.

| Setting | What it does |
| --- | --- |
| `default_permissions = "main"` | Uses the profile defined below. |
| `[permissions.main]` `extends = ":workspace"` | Starts from Codex's standard profile: read broadly, write only in the workspace and temp folders. |
| `[permissions.main.filesystem]` path `= "deny"` | Blocks iCloud Drive. |
| `[approval_policy.granular]` `sandbox_approval = false` | Codex can't offer to rerun a command outside the sandbox. |
| `rules = true`, `mcp_elicitations = true` | Those two kinds of prompts still reach you; only the sandbox escape is turned off. |

## What this means day to day

- **Reads:** agents can read almost anything except iCloud Drive.
- **Writes:** both sandboxes only allow writes in the current project and temp folders. That's each tool's default, not something set here, and it's narrower than the goal of otherwise free access. A command that writes elsewhere fails instead of asking, because the way out is turned off. Rebuilds hit this, for example Nix writing to `~/.cache/nix` or reaching its daemon socket. To allow a specific location, add it to the sandbox settings rather than turning the way out back on.
- **Claude's own files:** Claude Code always protects its settings and instruction files from sandboxed commands. Its Edit and Write tools still work there, with your approval.

## Gaps and open questions

- **Claude:** MCP servers and hooks run outside the sandbox. Only the deny rules and the servers' own behaviour stand between them and the folder.
- **Codex `deny`:** the Codex docs disagree on whether `"deny"` blocks only reads or reads and writes. Reads are blocked either way.
- **Codex `sandbox_approval = false`:** the docs only describe what `true` does. That `false` turns the prompt off is inferred from how the neighbouring settings are described.
- **Codex desktop app:** the docs say the CLI and IDE extension share config layers but don't say whether the desktop app reads `/etc/codex/config.toml`.
- **Scope:** this covers Claude Code and Codex on the Mac only. Any other agent, or a tool launched with settings that override these, isn't covered. The Pi has none of this.

To check the setup, ask each agent to list the iCloud Drive folder. It should fail.
