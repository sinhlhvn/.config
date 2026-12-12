# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository overview

This is the user's `~/.config` directory tracked as a git repo. It holds settings for several macOS tools, but **only a subset is version-controlled** — see `.gitignore`: `htop/*`, `git/*`, and `raycast/*` are excluded because those tools rewrite their own files and the contents are machine-specific.

The tracked surface is wider than those three exclusions suggest: `nvim/`, `wezterm/`, `herdr/`, `karabiner/`, `aerospace/`, `theme/`, `opencode/`, `gh/`, `zsh/`, and `cagent/`, plus `AGENTS.md`, `CLAUDE.md`, `install.sh`, and `.gitignore`.

When asked to "edit a config", first check whether the target path is gitignored. If it is, edits are still useful to the user locally but won't be committed — call this out.

## Where the real content lives

Almost all non-trivial configuration is the Neovim setup under `nvim/`. **Read `nvim/CLAUDE.md` before touching anything in that tree** — it documents the LazyVim layout, the deliberate non-default behaviors (autoformat off, `jk`→`<Esc>`, dap-ui auto-open disabled, fzf-lua showing dotfiles), and the conventions for adding/overriding plugins.

`wezterm/` has its own `wezterm/CLAUDE.md`; read it before changing `wezterm.lua`. Don't duplicate or restate either file here — defer to them.

The repository root, `nvim/`, and `wezterm/` each carry an `AGENTS.md` alongside the `CLAUDE.md`. They are separate files, not symlinks, so a factual correction to one belongs in the other too.

## Linting

- Lua (everything under `nvim/lua/`): `stylua .` from `nvim/` (config in `nvim/stylua.toml` — 2-space indent, 120 col). Run before committing Lua changes.

There is no project-wide build, test, or run step — these are static config files consumed by their respective applications at startup.

## Other tracked configs

- `karabiner/` — Karabiner-Elements. Both `karabiner.json` and the `automatic_backups/` snapshots are tracked. The app rewrites `karabiner.json` itself, so expect churn there. There is no `assets/` subtree.
- `aerospace/aerospace.toml` — AeroSpace tiling window manager. AeroSpace hardcodes `~/.config/aerospace/aerospace.toml` as its second search path (after `~/.aerospace.toml`); it does not read `$XDG_CONFIG_HOME`, so this only works because the repo *is* `~/.config`. Validate changes with `aerospace reload-config --dry-run --no-gui --warnings-as-errors`. Window rules use the 0.21 `if = 'test %{app-bundle-id} = …'` form, not the soft-deprecated `if.app-id` subkeys — see `man aerospace-test` for the interpolation variables.
- `herdr/` — Herdr terminal multiplexer. Only `config.toml` is hand-edited; the tracked `session.json`, `.plugins.lock`, and `config.toml.bak.*` are all rewritten by the app and show up as noise in `git status`. Its `*.log` files are gitignored.
- `theme/apply-theme` — reconciles the dark/light mode across WezTerm, Herdr, and running Neovim instances. Invoked from `wezterm.lua` via `background_child_process`; needs `herdr`, `jq`, and `nvim` on PATH.
- `nvim/.neoconf.json` — enables `neodev` so `lua_ls` resolves Neovim and plugin APIs while editing this config in Neovim itself.
- `gh/`, `opencode/`, `cagent/` — small single-file configs. `gh/config.yml` is stock apart from the `co` alias; `cagent/` holds only generated state (a uuid and a first-run marker).
- `zsh/` — the interactive-shell config, as two files sourced from `~/.zshrc`. `~/.zshrc` itself is **not** in this repo: unlike git, zsh does not read an XDG path on its own (that needs `ZDOTDIR`), so it stays in `$HOME` and is reduced to a short list of `source` lines. `options.zsh` carries history, `setopt`s and completion; `interactive.zsh` carries the fzf environment, keybindings and aliases.

  The order those two are sourced in is load-bearing. `options.zsh` goes first, before any tool init. `interactive.zsh` goes near the end because its `bindkey` needs zsh-autosuggestions to have defined its widget — but still *before* zsh-syntax-highlighting, which wraps every widget defined ahead of it and therefore has to remain the last line of `~/.zshrc`.

## Untracked but present

- `git/ignore` and `raycast/` exist on disk and are gitignored. `git/ignore` is the user's global gitignore — git picks it up automatically because it sits at the XDG default path (`~/.config/git/ignore`), *not* via `core.excludesFile`, which is unset.
- `htop/` is gitignored and currently empty; there is no `htoprc` here.
- `install.sh` (tracked, despite its position in this list) installs the external tools the tracked configs call by name (`--check` reports what's missing and exits 1, `--dry-run` prints the brew commands, `--all` includes optional extras). When a config starts depending on a new binary, add a row to its tool table. It is untracked but not ignored.
- `mcp-atlassian/` (Jira/Confluence tokens in `.env`) and `openvpn-csocvpn/` (VPN private key) are gitignored because they hold credentials. Never commit them: GitHub push protection rejects the push.

## Known cruft

`.DS_Store`, `.nvimlog`, and `nvim/.nvimlog` are tracked but shouldn't be. Don't treat them as configuration, and don't add more.
