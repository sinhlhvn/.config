# Sourced from ~/.zshrc, after the tool init block and *before*
# zsh-syntax-highlighting.
#
# Two things here depend on that position: the `bindkey` below needs
# zsh-autosuggestions to have defined its widget already, and syntax
# highlighting has to wrap every widget, so it stays last in ~/.zshrc.

# ---------------------------------------------------------------------------
# fzf
#
# `fzf --zsh` binds Ctrl+T (files), Ctrl+R (history) and Alt+C (cd). These
# variables are read when a widget fires, not when fzf is sourced, so they are
# fine to set after the init line in ~/.zshrc.
#
# fd rather than find: it honours .gitignore, skips .git, and is what the
# fzf-lua files picker in nvim already uses.
# ---------------------------------------------------------------------------
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS='--height 60% --layout=reverse --border=rounded --info=inline'

export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :300 {}' --preview-window=right:60%:wrap"

export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {}'"

# ---------------------------------------------------------------------------
# Keys
# ---------------------------------------------------------------------------
# Accept the whole suggestion without reaching for the arrow keys. The default
# right-arrow binding still works.
bindkey '^ ' autosuggest-accept

# ---------------------------------------------------------------------------
# Aliases
#
# eza, bat and fd were already installed and unused.
# ---------------------------------------------------------------------------
alias ls='eza --icons --group-directories-first'
alias ll='eza -lah --icons --git --group-directories-first'
alias la='eza -a --icons --group-directories-first'
alias lt='eza --tree --level=2 --icons --group-directories-first'

alias cat='bat'
# bat without the line numbers and frame, for piping or copying out of a pane.
alias catp='bat --plain'

alias g='git'
alias gs='git status -sb'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -20'
alias lg='lazygit'
alias v='nvim'

# Back to the repo root from anywhere inside it.
alias cdr='cd "$(git rev-parse --show-toplevel)"'

export EDITOR=nvim
export VISUAL=nvim
# Man pages in nvim: real search, jumps and `gO` for the section outline.
export MANPAGER='nvim +Man!'
