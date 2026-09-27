# Repository instructions

This repository is the user's `~/.config` directory. Only a subset is version-controlled; check `.gitignore` before editing a config. Edits to ignored files can still be useful locally, but clearly note that they will not be committed.

## Tracked configuration

- `nvim/` contains the main Neovim configuration. Follow `nvim/AGENTS.md` before changing anything in that tree.
- `wezterm/` contains the WezTerm configuration. Follow `wezterm/AGENTS.md` before changing anything in that tree.
- `karabiner/` tracks `karabiner.json` and the `automatic_backups/` snapshots. Karabiner-Elements rewrites `karabiner.json` itself, so expect churn. There is no `assets/` subtree.
- `herdr/` tracks the Herdr multiplexer config. Only `config.toml` is hand-edited; the tracked logs, `session.json`, `.plugins.lock`, and `config.toml.bak.*` are app-written noise.
- `theme/apply-theme` reconciles dark/light across WezTerm, Herdr, and running Neovim instances. It is called from `wezterm.lua` and needs `herdr`, `jq`, and `nvim` on PATH.
- `gh/`, `opencode/`, and `cagent/` are small single-file configs; `cagent/` holds only generated state.
- `.gitignore` controls the intentionally machine-specific configuration excluded from version control.

## Ignored local configuration

- `git/ignore` and `raycast/` are present locally but ignored. `htop/` is ignored as well and is currently empty — there is no `htoprc` in this tree.
- `git/ignore` is the user's global gitignore. Git reads it automatically because it sits at the XDG default path (`~/.config/git/ignore`); `core.excludesFile` is not set.

## Untracked but not ignored

- `install.sh` installs the external tools the tracked configs call by name (`--check` reports what is missing and exits 1, `--dry-run` prints the brew commands, `--all` adds optional extras). When a config starts depending on a new binary, add a row to its tool table.
- `mcp-atlassian/` and `openvpn-csocvpn/` are untracked and unignored.
- `.DS_Store`, `.nvimlog`, and `nvim/.nvimlog` are tracked but should not be; do not treat them as configuration.

## Validation

There is no repository-wide build or test command. These are static configuration files consumed by their applications. For Lua under `nvim/`, run `stylua .` from `nvim/` before committing changes.

## Claude compatibility

Treat applicable `CLAUDE.md` files as repository guidance as well. `AGENTS.md` and `CLAUDE.md` in the same scope are separate files, not symlinks, so a factual correction to one belongs in the other. If they still differ, flag the conflict rather than silently choosing one.
