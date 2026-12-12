# Sourced from ~/.zshrc, first — before any tool init.
#
# ~/.zshrc itself stays a short list of `source` lines so the pieces that
# belong to this repo are tracked with the rest of the config. Order matters in
# there: zsh-syntax-highlighting wraps every widget defined before it, so it has
# to remain the last thing the file does.

# ---------------------------------------------------------------------------
# History
#
# /etc/zshrc ships HISTSIZE=2000 / SAVEHIST=1000 and no sharing, which is the
# wrong shape for this setup: Herdr runs six panes at once, and without
# SHARE_HISTORY each pane holds its own list and the last one to exit
# overwrites the rest. INC_APPEND_HISTORY writes per command rather than at
# exit, so a pane that is killed — or an agent that exits hard — does not take
# its history with it.
# ---------------------------------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=200000
SAVEHIST=200000

setopt SHARE_HISTORY          # one list across every pane, live
setopt INC_APPEND_HISTORY     # append per command, not at shell exit
setopt EXTENDED_HISTORY       # record timestamp + duration
setopt HIST_IGNORE_ALL_DUPS   # a repeated command moves up instead of stacking
setopt HIST_IGNORE_SPACE      # a leading space keeps a command out of history
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY            # expand !! into the prompt instead of running it

# ---------------------------------------------------------------------------
# Shell behaviour
# ---------------------------------------------------------------------------
setopt AUTO_CD                # a bare path is a cd
setopt AUTO_PUSHD             # every cd pushes, so `cd -<Tab>` is a jump list
setopt PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt INTERACTIVE_COMMENTS   # `#` comments at the prompt, for pasted snippets
setopt NO_BEEP

# ---------------------------------------------------------------------------
# Completion
#
# brew's shellenv (from ~/.zprofile) already puts its site-functions on FPATH,
# so this picks up the completions gh, herdr and friends install there. The
# dump file goes under XDG state instead of littering the home root.
# ---------------------------------------------------------------------------
ZSH_COMPDUMP="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/zcompdump"
mkdir -p "${ZSH_COMPDUMP:h}"
autoload -Uz compinit && compinit -d "$ZSH_COMPDUMP"

zstyle ':completion:*' menu select
# Case-insensitive, then partial-word, then substring — each tried in turn, so
# `cd dow<Tab>` and `cd Dow<Tab>` both land on Downloads.
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:descriptions' format '%F{yellow}%d%f'
zstyle ':completion:*' group-name ''
