### Starship

eval "$(starship init zsh)"

### Syntax highlighting

for f in /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh /run/current-system/sw/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  if [[ -r $f ]]; then
    source $f
    break
  fi
done
unset f

### Completion initialization

autoload -U compinit; compinit

### Ctrl+Left/Right/Backaspace

bindkey "^[[1;5C" forward-word
bindkey "^[[1;5D" backward-word
bindkey '^?' backward-delete-char
bindkey '^H' backward-kill-word

### History

export HISTFILE=$HOME/.zsh_history
export HISTSIZE=1000000000
export SAVEHIST=$HISTSIZE
setopt EXTENDED_HISTORY

### Prefix history search using arrow keys

autoload -U up-line-or-beginning-search
autoload -U down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

zmodload zsh/terminfo
bindkey "$terminfo[kcuu1]" up-line-or-beginning-search
bindkey "$terminfo[kcud1]" down-line-or-beginning-search

### Enable highlighting for tab completions

zstyle ':completion:*' menu select

### Automatic cd

setopt autocd

### 1-parameter mv and cp

function mv() {
  if [ "$#" -ne 1 ] || [ ! -e "$1" ]; then
    command mv "$@"
    return
  fi

  newfilename="$1"
  vared newfilename
  command mv -v -- "$1" "$newfilename"
}

function cp() {
  if [ "$#" -ne 1 ] || [ ! -e "$1" ]; then
    command cp "$@"
    return
  fi

  newfilename="$1"
  vared newfilename
  command cp -v -r -- "$1" "$newfilename"
}

### Double escape key toggles sudo

source $HOME/.zsh_sudo

### Use eza instead of ls

alias ls='eza'
alias ll='eza --long --group --git'
alias la='ll -a'

### Safe rm

alias rm='trash'

### Ghostty for ssh

alias ssh='ghostty +ssh --'

### Use NeoVim as default editor

export EDITOR=nvim
export VISUAL=$EDITOR
alias vi='nvim'
alias vim='nvim'
alias vimdiff='nvim -d'

# Suffix aliases
alias -s {css,html,java,jl,js,json,latte,md,php,py,scala,scss,svelte,tex,ts,tsx,txt,vue}=vim

### Zoxide initialization

eval "$(zoxide init zsh)"

# Configure Zoxide to use non-exact matching in interactive mode
export _ZO_FZF_OPTS="--bind=ctrl-z:ignore,btab:up,tab:down --cycle --keep-right --border=sharp --height=45% --info=inline --layout=reverse --tabstop=2 --exit-0"

### Fzf configuration (Ctrl+T fuzzy find)

source <(fzf --zsh)
export FZF_DEFAULT_COMMAND='rg --files'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND

### Always launch julia with project activated

alias julia='julia --project'

### Auto-detach nautilus

alias nautilus='nohup nautilus . &>/dev/null &;disown'

### Update everything

alias up='
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update &&
    sudo apt-get dist-upgrade -y &&
    sudo apt-get autoremove -y &&
    sudo apt-get autoclean &&
  fi &&
  if [ -w "$(npm config get prefix)" ] 2>/dev/null; then
    sudo npm -g update &&
  fi &&
  $HOME/.tmux/plugins/tpm/bin/update_plugins all &&
  nvim --headless -c "PlugUpgrade|PlugUpdate" -c "TSUpdateSync" -c "MasonUpdate" -c "qa" &&
  if command -v rustup >/dev/null 2>&1; then
    rustup update &&
  fi &&
  if command -v cargo >/dev/null 2>&1; then
    cargo install-update -a &&
  fi &&
  if command -v juliaup >/dev/null 2>&1; then
    juliaup self update &&
    juliaup update &&
  fi &&
  if command -v pipx >/dev/null 2>&1; then
    pipx upgrade-all &&
  fi &&
  if command -v uv >/dev/null 2>&1; then
    uv tool upgrade --all
  fi'

# >>> juliaup initialize >>>

# !! Contents within this block are managed by juliaup !!

path=("${HOME}/.juliaup/bin" $path)
export PATH
# Tab completion for juliaup and julia channel selection
[ -f "${HOME}/.julia/juliaup/completions/zsh.zsh" ] && source "${HOME}/.julia/juliaup/completions/zsh.zsh"

# <<< juliaup initialize <<<

# pnpm
export PNPM_HOME="/home/marekdedic/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
