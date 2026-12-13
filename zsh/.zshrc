# ~/.zshrc, a symlink into github.com/MojangPlsFix/setup: edit it there and commit.

# PATH: user bins, Rust (rustup, cargo and `cargo install`ed tools) and bun
typeset -U path
export BUN_INSTALL=$HOME/.bun
path=(~/.local/bin ~/.cargo/bin $BUN_INSTALL/bin $path)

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
bindkey '^[[3;5~' kill-word             # Ctrl+Delete: delete the next word
bindkey '^[[1;5C' forward-word          # Ctrl+Right
bindkey '^[[1;5D' backward-word         # Ctrl+Left
bindkey '^[w'     kill-region           # Alt+W: cut from the mark to the cursor
bindkey -s '^[l'  '^q ls\n'             # Alt+L: run ls, keep what you typed
bindkey ' '       magic-space           # Space: expand history references like !!
bindkey '^X^E'    edit-command-line     # Ctrl+X Ctrl+E: edit the command in $EDITOR
bindkey '^[m'     copy-prev-shell-word  # Alt+M: copy the previous word

# Completion: arrow-key menu, case-insensitive matching
# Completions that a tool prints itself are cached in fpath, so compinit loads them on the first
# Tab; an eval at startup parses them every time (uv's is 570 KB and cost 34 ms per shell).
# A cache file is regenerated when its tool was installed after it (`uv self update`, a rustup
# update). Installers keep the build time as mtime, so the install time comes from the binary's
# ctime.
() {
  local dir=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/completions tool cmd
  local -a installed cached
  fpath=($dir $fpath)
  zmodload -F zsh/stat b:zstat
  for tool cmd in \
    uv     'uv generate-shell-completion zsh' \
    uvx    'uvx --generate-shell-completion zsh' \
    rustup 'rustup completions zsh' \
    cargo  'rustup completions zsh cargo'
  do
    (( $+commands[$tool] )) || continue
    zstat -A installed +ctime -- $commands[$tool]
    [[ -f $dir/_$tool ]] && zstat -A cached +mtime -- $dir/_$tool && (( cached[1] >= installed[1] )) && continue
    mkdir -p $dir && eval $cmd >| $dir/_$tool.tmp && mv -f $dir/_$tool.tmp $dir/_$tool
  done
}
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
[[ -s $BUN_INSTALL/_bun ]] && source $BUN_INSTALL/_bun  # bun completions, from `bun completions`

# nvm: loading nvm.sh at startup is slow, so the default Node goes on PATH directly and nvm
# itself loads on the first `nvm`, or on the first command in a folder with an .nvmrc.
export NVM_DIR=$HOME/.nvm
if [[ -s $NVM_DIR/nvm.sh ]]; then
  () {  # follow the alias files default -> lts/* -> lts/<name> -> vX.Y.Z without loading nvm
    local name=default
    local -a seen
    while [[ $name != v* ]]; do
      [[ -r $NVM_DIR/alias/$name ]] && (( ! ${seen[(Ie)$name]} )) || return
      seen+=($name)
      name=$(<$NVM_DIR/alias/$name)
      name=${name//[$'\r\n']}
    done
    [[ -d $NVM_DIR/versions/node/$name/bin ]] && path=($NVM_DIR/versions/node/$name/bin $path)
  }
  _nvm_load() {
    add-zsh-hook -d preexec _nvm_preexec
    unfunction nvm _nvm_preexec _nvm_load
    source $NVM_DIR/nvm.sh --no-use
    [[ -s $NVM_DIR/bash_completion ]] && source $NVM_DIR/bash_completion
    if [[ -n $(nvm_find_nvmrc) ]]; then nvm use --silent; else nvm use --silent default; fi
  }
  nvm() { _nvm_load && nvm "$@" }
  _nvm_preexec() {
    local dir=$PWD
    while true; do
      [[ -f $dir/.nvmrc ]] && { _nvm_load; return }
      [[ $dir == / ]] && return
      dir=${dir:h}
    done
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook preexec _nvm_preexec
fi

# Prompt: Oh My Posh; streaming (beta) keeps one render process per session and
# lets slow segments fill in after the prompt appears. Remove the export if it glitches.
export POSH_STREAMING=100
eval "$(oh-my-posh init zsh --config ~/.config/oh-my-posh/theme.omp.json)"

# fzf: Ctrl-R fuzzy history, Ctrl-T insert a file path, Alt-C cd into a folder, **<Tab> fuzzy completion.
# Paths come from fd, set up like fzf's own file walker (hidden files, symlinks followed, .git and
# node_modules skipped); inside git repos fd also skips what .gitignore lists. Previews: bat for
# files, eza for folders.
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git --exclude node_modules'
export FZF_CTRL_T_COMMAND='fd --hidden --follow --exclude .git --exclude node_modules'
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git --exclude node_modules'
export FZF_CTRL_T_OPTS="--preview '[ -d {} ] && eza --tree --level=1 --icons=always --color=always {} || bat --color=always --style=numbers --line-range=:500 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=1 --icons=always --color=always {}'"
_fzf_compgen_path() { ${(z)FZF_CTRL_T_COMMAND} . $1 }  # **<Tab>
_fzf_compgen_dir()  { ${(z)FZF_ALT_C_COMMAND} . $1 }   # **<Tab> after cd
source <(fzf --zsh)

# ls is eza: icons, and a Git column in long listings. l, la, ll and lsa as in Oh My Zsh.
alias ls='eza --icons=auto --git'
alias l='ls -lah' la='ls -lAh' ll='ls -lh' lsa='ls -lah'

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
