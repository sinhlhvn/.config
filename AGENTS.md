# Repository instructions

This repository is the user's `~/.config` directory. Only a subset is version-controlled; check `.gitignore` before editing a config. Edits to ignored files can still be useful locally, but clearly note that they will not be committed.

## Tracked configuration

- `nvim/` contains the main Neovim configuration. Follow `nvim/AGENTS.md` before changing anything in that tree.
- `wezterm/` contains the WezTerm configuration. Follow `wezterm/AGENTS.md` before changing anything in that tree.
- `karabiner/` tracks `karabiner.json` and the `automatic_backups/` snapshots. Karabiner-Elements rewrites `karabiner.json` itself, so expect churn. There is no `assets/` subtree.
- `aerospace/aerospace.toml` configures the AeroSpace tiling window manager. AeroSpace hardcodes `~/.config/aerospace/aerospace.toml` as a search path rather than reading `$XDG_CONFIG_HOME`, so it works only because this repo is `~/.config`. Validate with `aerospace reload-config --dry-run --no-gui --warnings-as-errors`. Window rules use the 0.21 `if = 'test %{app-bundle-id} = …'` expression form, not the soft-deprecated `if.app-id` subkeys; `man aerospace-test` lists the interpolation variables.
- `herdr/` tracks the Herdr multiplexer config. Only `config.toml` is hand-edited; the tracked `session.json`, `.plugins.lock`, and `config.toml.bak.*` are app-written noise; its `*.log` files are gitignored.
- `theme/apply-theme` reconciles dark/light across WezTerm, Herdr, and running Neovim instances. It is called from `wezterm.lua` and needs `herdr`, `jq`, and `nvim` on PATH.
- `zsh/` holds the interactive-shell config. `~/.zshrc` is *not* in this repo and is not an XDG path zsh reads on its own; it stays in `$HOME` as a short list of `source` lines and pulls `options.zsh` (history, setopts, completion) and `interactive.zsh` (fzf options, keys, aliases) from here. Order in `~/.zshrc` is load-bearing: `interactive.zsh` binds a zsh-autosuggestions widget so it must follow that plugin, and zsh-syntax-highlighting wraps every widget defined before it so it must stay last.
- `gh/`, `opencode/`, and `cagent/` are small single-file configs; `cagent/` holds only generated state.
- `.gitignore` controls the intentionally machine-specific configuration excluded from version control.

## Ignored local configuration

- `git/ignore` and `raycast/` are present locally but ignored. `htop/` is ignored as well and is currently empty — there is no `htoprc` in this tree.
- `git/ignore` is the user's global gitignore. Git reads it automatically because it sits at the XDG default path (`~/.config/git/ignore`); `core.excludesFile` is not set.

## Tooling and leftovers

- `install.sh` (tracked) installs the external tools the tracked configs call by name (`--check` reports what is missing and exits 1, `--dry-run` prints the brew commands, `--all` adds optional extras). When a config starts depending on a new binary, add a row to its tool table.
- `mcp-atlassian/` and `openvpn-csocvpn/` hold credentials (API tokens, a VPN private key) and are gitignored; never commit them.
- `.DS_Store`, `.nvimlog`, and `nvim/.nvimlog` are tracked but should not be; do not treat them as configuration.

## Validation

There is no repository-wide build or test command. These are static configuration files consumed by their applications. For Lua under `nvim/`, run `stylua .` from `nvim/` before committing changes.

## Claude compatibility

Treat applicable `CLAUDE.md` files as repository guidance as well. `AGENTS.md` and `CLAUDE.md` in the same scope are separate files, not symlinks, so a factual correction to one belongs in the other. If they still differ, flag the conflict rather than silently choosing one.
