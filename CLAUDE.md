# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository overview

This is the user's `~/.config` directory tracked as a git repo. It holds settings for several macOS tools, but **only a subset is version-controlled** — see `.gitignore`: `htop/*`, `git/*`, and `raycast/*` are excluded because those tools rewrite their own files and the contents are machine-specific.

The tracked surface is wider than those three exclusions suggest: `nvim/`, `wezterm/`, `herdr/`, `karabiner/`, `theme/`, `opencode/`, `gh/`, and `cagent/`, plus `AGENTS.md`, `CLAUDE.md`, and `.gitignore`.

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
- `herdr/` — Herdr terminal multiplexer. Only `config.toml` is hand-edited; the tracked `herdr-client.log`, `herdr-server.log`, `session.json`, `.plugins.lock`, and `config.toml.bak.*` are all rewritten by the app and show up as noise in `git status`.
- `theme/apply-theme` — reconciles the dark/light mode across WezTerm, Herdr, and running Neovim instances. Invoked from `wezterm.lua` via `background_child_process`; needs `herdr`, `jq`, and `nvim` on PATH.
- `nvim/.neoconf.json` — enables `neodev` so `lua_ls` resolves Neovim and plugin APIs while editing this config in Neovim itself.
- `gh/`, `opencode/`, `cagent/` — small single-file configs. `gh/config.yml` is stock apart from the `co` alias; `cagent/` holds only generated state (a uuid and a first-run marker).

## Untracked but present

- `git/ignore` and `raycast/` exist on disk and are gitignored. `git/ignore` is the user's global gitignore — git picks it up automatically because it sits at the XDG default path (`~/.config/git/ignore`), *not* via `core.excludesFile`, which is unset.
- `htop/` is gitignored and currently empty; there is no `htoprc` here.
- `install.sh` installs the external tools the tracked configs call by name (`--check` reports what's missing and exits 1, `--dry-run` prints the brew commands, `--all` includes optional extras). When a config starts depending on a new binary, add a row to its tool table. It is untracked but not ignored.
- `mcp-atlassian/` and `openvpn-csocvpn/` are untracked and not ignored.

## Known cruft

`.DS_Store`, `.nvimlog`, and `nvim/.nvimlog` are tracked but shouldn't be. Don't treat them as configuration, and don't add more.
