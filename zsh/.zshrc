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

# Keys: emacs mode, plus Home/End/Delete/Ctrl+arrows as xterm-style terminals send them
bindkey -e
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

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
