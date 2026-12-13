# ~/.zshrc, a symlink into github.com/MojangPlsFix/setup: edit it there and commit.

# PATH: user bins and bun
typeset -U path
export BUN_INSTALL=$HOME/.bun
path=(~/.local/bin $BUN_INSTALL/bin $path)

# History
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space

# Keys: the same as Oh My Zsh's lib/key-bindings.zsh, emacs mode. Ctrl-R comes from fzf below.
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
# Bind what xterm-style terminals send and, where it differs, what terminfo says the key sends
() {
  local widget seq cap
  for widget seq cap in \
    up-line-or-beginning-search   '^[[A'  kcuu1 \
    down-line-or-beginning-search '^[[B'  kcud1 \
    beginning-of-line             '^[[H'  khome \
    end-of-line                   '^[[F'  kend  \
    up-line-or-history            '^[[5~' kpp   \
    down-line-or-history          '^[[6~' knp   \
    reverse-menu-complete         '^[[Z'  kcbt  \
    delete-char                   '^[[3~' kdch1
  do
    bindkey $seq $widget
    [[ -n ${terminfo[$cap]} ]] && bindkey ${terminfo[$cap]} $widget
  done
}
bindkey '^?'      backward-delete-char  # Backspace
bindkey '^[[3;5~' kill-word             # Ctrl+Delete: delete the next word
bindkey '^[[1;5C' forward-word          # Ctrl+Right
bindkey '^[[1;5D' backward-word         # Ctrl+Left
bindkey '^[w'     kill-region           # Alt+W: cut from the mark to the cursor
bindkey -s '^[l'  '^q ls\n'             # Alt+L: run ls, keep what you typed
bindkey ' '       magic-space           # Space: expand history references like !!
bindkey '^X^E'    edit-command-line     # Ctrl+X Ctrl+E: edit the command in $EDITOR
bindkey '^[m'     copy-prev-shell-word  # Alt+M: copy the previous word

# Completion: arrow-key menu, case-insensitive matching
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# Prompt: Oh My Posh; streaming (beta) keeps one render process per session and
# lets slow segments fill in after the prompt appears. Remove the export if it glitches.
export POSH_STREAMING=100
eval "$(oh-my-posh init zsh --config ~/.config/oh-my-posh/theme.omp.json)"

# fzf: Ctrl-R fuzzy history, Ctrl-T insert a file path, Alt-C cd into a folder, **<Tab> fuzzy completion
source <(fzf --zsh)

# Plugins last: highlighting wraps the widgets defined above, autosuggestions go after it.
# MANUAL_REBIND skips re-wrapping every widget on each prompt (measured: ~9 ms per Enter).
# Fedora/Debian/Ubuntu install them to /usr/share/<plugin>, Arch to /usr/share/zsh/plugins/<plugin>.
for f in /usr/share/{zsh/plugins/,}zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  [[ -r $f ]] && { source $f; break; }
done
ZSH_AUTOSUGGEST_MANUAL_REBIND=1
for f in /usr/share/{zsh/plugins/,}zsh-autosuggestions/zsh-autosuggestions.zsh; do
  [[ -r $f ]] && { source $f; break; }
done
unset f

# Machine-specific settings and secrets live outside the repo
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local

# zoxide: `z <part of a path>` jumps to a directory you've used before, `zi` picks one with fzf.
# Must come after compinit (its completions) and at the end (zoxide's own instructions).
eval "$(zoxide init zsh)"
