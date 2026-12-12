#!/bin/zsh

# >>> usage
# Install the external tools this ~/.config tree expects.
#
# Every entry below is here because something tracked in this repo calls it by
# name. The "why" column names that caller, so an entry can be re-checked
# against the config instead of taken on trust.
#
#   ./install.sh              install the core set
#   ./install.sh --all        core + optional
#   ./install.sh --check      report what is missing, install nothing;
#                             exit 1 if anything is missing
#   ./install.sh --dry-run    print the brew commands, run nothing
#
# Safe to re-run: anything Homebrew already has is skipped.
# <<< usage

set -u

# --------------------------------------------------------------------------
# Tool table:  kind | brew name | binary | why
#
# `binary` is what the configs actually invoke; it differs from the formula
# name often enough (ripgrep/rg, neovim/nvim, delve/dlv) to be worth stating.
# Use "-" where a package installs no command of its own.
# --------------------------------------------------------------------------
core=(
  # terminal + multiplexer
  "cask|wezterm|wezterm|wezterm/wezterm.lua"
  "formula|herdr|herdr|herdr/config.toml; driven by theme/apply-theme"

  # editor
  "formula|neovim|nvim|nvim/ — the LazyVim config"
  "formula|git|git|nvim gitsigns, herdr worktrees, this repo"

  # pickers and search used by LazyVim + the editor.fzf extra
  "formula|fzf|fzf|lazyvim.plugins.extras.editor.fzf"
  "formula|ripgrep|rg|fzf-lua live_grep"
  "formula|fd|fd|fzf-lua files picker; FZF_DEFAULT_COMMAND in zsh/interactive.zsh"

  # the interactive shell (zsh/options.zsh, zsh/interactive.zsh)
  "formula|eza|eza|zsh/interactive.zsh ls/ll/la/lt aliases and the Alt+C preview"
  "formula|bat|bat|zsh/interactive.zsh cat alias and the Ctrl+T preview"
  "formula|zoxide|zoxide|~/.zshrc: the z/zi jump commands"
  "formula|starship|starship|~/.zshrc: the prompt"
  "formula|zsh-autosuggestions|-|~/.zshrc; zsh/interactive.zsh binds its accept widget"
  "formula|zsh-syntax-highlighting|-|~/.zshrc, sourced last"

  # called by name from tracked configs
  "formula|jq|jq|theme/apply-theme parses herdr api snapshot"
  "formula|lazygit|lazygit|herdr/config.toml popup on prefix+alt+g"
  "formula|gh|gh|gh/config.yml"

  # toolchains Mason needs to build the entries in nvim/lua/plugins/mason.lua
  "formula|go|go|lang.go extra; Mason builds gopls/goimports/gofumpt from source"
  "formula|node|node|Mason's npm packages: prettierd, markdownlint-cli2, markdown-toc, kulala-fmt, json-lsp"
  "formula|python|python3|Mason's pip packages: xmlformatter, basedpyright"
  "formula|uv|uv|lazyvim.plugins.extras.lang.python venv handling"
  "formula|delve|dlv|Go debugging via lazyvim.plugins.extras.dap.core"

  # repo hygiene
  "formula|stylua|stylua|AGENTS.md requires it before committing Lua"

  # keyboard
  "cask|karabiner-elements|-|karabiner/karabiner.json (no CLI; detected as a cask)"

  # window management
  # Full tap path on purpose: the cask is not in homebrew-cask, so a bare
  # 'aerospace' resolves only on a machine that already tapped nikitabobko/tap.
  # The presence check still passes, because it looks for the binary first.
  "cask|nikitabobko/tap/aerospace|aerospace|aerospace/aerospace.toml"

  # agent tooling with tracked config
  "formula|opencode|opencode|opencode/opencode.json"
)

optional=(
  "formula|ollama|ollama|opencode/opencode.json points its models at localhost:11434"
  "formula|imagemagick|magick|snacks.image (nvim/lua/plugins/snacks-image.lua) needs it for non-PNG images"
  "cask|font-jetbrains-mono|-|only outside WezTerm — WezTerm ships JetBrains Mono built in"
  "cask|font-symbols-only-nerd-font|-|only outside WezTerm — WezTerm ships Symbols Nerd Font Mono built in"
  "formula|pngpaste|pngpaste|nvim/lua/plugins/snacks-explorer.lua: clipboard image paste on gp"
)

# --------------------------------------------------------------------------
# Arguments
# --------------------------------------------------------------------------
want_optional=0
check_only=0
dry_run=0

while (( $# )); do
  case "$1" in
    --all)     want_optional=1 ;;
    --check)   check_only=1 ;;
    --dry-run) dry_run=1 ;;
    -h|--help)
      # Delimited, not line-numbered: the header can grow or move without
      # silently truncating --help.
      sed -n '/^# >>> usage$/,/^# <<< usage$/p' "$0" \
        | sed '1d; $d; s/^# \{0,1\}//'
      exit 0
      ;;
    *)
      print -u2 "install.sh: unknown option: $1 (try --help)"
      exit 2
      ;;
  esac
  shift
done

# --------------------------------------------------------------------------
# Preflight
# --------------------------------------------------------------------------
if [[ "$(uname -s)" != "Darwin" ]]; then
  print -u2 "install.sh: this config is macOS-only (Karabiner, WezTerm cask, pbcopy)."
  exit 1
fi

if ! command -v brew >/dev/null 2>&1; then
  print -u2 "install.sh: Homebrew is required but not on PATH."
  print -u2 ""
  print -u2 "  /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
  print -u2 ""
  print -u2 "Then re-run this script."
  exit 1
fi

# nvim-treesitter compiles parsers on first launch and Mason builds Go tools
# from source; both need a working compiler.
if ! xcode-select -p >/dev/null 2>&1; then
  print "→ Xcode Command Line Tools are missing (needed to compile treesitter parsers)."
  if (( dry_run || check_only )); then
    print "  would run: xcode-select --install"
  else
    xcode-select --install
    print "  Finish the GUI installer, then re-run this script."
    exit 1
  fi
fi

# --------------------------------------------------------------------------
# Work out what is missing
# --------------------------------------------------------------------------
typeset -a missing_formulae missing_casks
typeset -a report_present report_missing

installed_formulae="$(brew list --formula -1 2>/dev/null)"
installed_casks="$(brew list --cask -1 2>/dev/null)"

survey() {
  local entry kind name binary why
  for entry in "$@"; do
    IFS='|' read -r kind name binary why <<<"$entry"

    local present=0

    # Check the command first: it is the question the configs actually ask, and
    # the brew name does not always answer it. `python` is kept as `python@3.13`
    # in the formula list, and a tool installed outside Homebrew still counts.
    if [[ "$binary" != "-" ]] && command -v "$binary" >/dev/null 2>&1; then
      present=1
    elif [[ "$kind" == "formula" ]]; then
      print -r -- "$installed_formulae" | grep -qxF "$name" && present=1
    else
      print -r -- "$installed_casks" | grep -qxF "$name" && present=1
    fi

    if (( present )); then
      report_present+=("$name")
      continue
    fi

    report_missing+=("$(printf '%-28s %s' "$name" "$why")")
    if [[ "$kind" == "formula" ]]; then
      missing_formulae+=("$name")
    else
      missing_casks+=("$name")
    fi
  done
}

survey "${core[@]}"
(( want_optional )) && survey "${optional[@]}"

# --------------------------------------------------------------------------
# Report
# --------------------------------------------------------------------------
print "Already installed: ${#report_present[@]}"
if (( ${#report_missing[@]} == 0 )); then
  print "Nothing to install — every tool this config needs is present."
else
  print ""
  print "Missing (${#report_missing[@]}):"
  printf '  %s\n' "${report_missing[@]}"
fi

if (( ! want_optional )); then
  print ""
  print "(optional extras not checked; re-run with --all to include them)"
fi

# --check is meant to be usable as a gate (CI, or a shell &&), so anything
# missing has to be a nonzero exit rather than a clean report.
if (( check_only )); then
  (( ${#report_missing[@]} )) && exit 1
  exit 0
fi
(( ${#report_missing[@]} == 0 )) && exit 0

# --------------------------------------------------------------------------
# Install
# --------------------------------------------------------------------------
print ""
run() {
  if (( dry_run )); then
    print "would run: $*"
  else
    print "→ $*"
    "$@" || { print -u2 "install.sh: failed: $*"; exit 1; }
  fi
}

(( ${#missing_formulae[@]} )) && run brew install "${missing_formulae[@]}"
(( ${#missing_casks[@]} ))    && run brew install --cask "${missing_casks[@]}"

# --------------------------------------------------------------------------
# What this script deliberately does not do
#
# Printed on a dry run too: these are the steps most easily forgotten, so
# withholding them from the mode meant for previewing the job is backwards.
# --------------------------------------------------------------------------
print ""
if (( dry_run )); then
  print "Dry run: nothing was installed. Steps that would still remain:"
else
  print "Done. Remaining steps that are not Homebrew's to do:"
fi
print ""
print "  • Neovim plugins + LSPs/formatters: launch nvim once, or run"
print "      nvim --headless '+Lazy! sync' +qa"
print "    Mason then installs the nvim/lua/plugins/mason.lua list on next start."
print "  • gh: run 'gh auth login' (gh/hosts.yml holds the account, not the token)."
print "  • Karabiner-Elements: grant Input Monitoring + Accessibility in"
print "    System Settings > Privacy & Security before karabiner.json takes effect."
print "  • AeroSpace: grant Accessibility in System Settings > Privacy &"
print "    Security, then launch it once; aerospace/aerospace.toml sets"
print "    start-at-login, so it is a one-time step."
if (( want_optional )); then
  print "  • ollama: run 'ollama pull qwen3-coder:30b' to match opencode/opencode.json."
fi
