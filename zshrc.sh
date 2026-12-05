# Author: Higor Rozan
# Lean config (no oh-my-zsh framework). Backup: ~/.zshrc.bak.*

export EDITOR=nvim
export PATH=$PATH:$HOME/.local/bin

# --- Homebrew prefix -------------------------------------------------------
# Differs by platform: /opt/homebrew (Apple silicon), /usr/local (Intel),
# /home/linuxbrew/.linuxbrew (Linux). Probed with a stat rather than
# `brew --prefix` to keep startup free of a subprocess.
for __p in /opt/homebrew /usr/local /home/linuxbrew/.linuxbrew; do
  [[ -x $__p/bin/brew ]] && BREW_PREFIX=$__p && break
done
unset __p
: ${BREW_PREFIX:=/opt/homebrew}

[[ -d $BREW_PREFIX/opt/container/bin ]] && \
  export PATH="$BREW_PREFIX/opt/container/bin:$PATH"  # Apple container CLI

# --- History ---
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS INC_APPEND_HISTORY

# --- Completion (brew site-functions + cached compinit) ---
fpath=($BREW_PREFIX/share/zsh/site-functions $fpath)
# Docker Desktop's completions (it appends its own block to this file when it
# updates; delete that block, this line covers it portably).
[[ -d $HOME/.docker/completions ]] && fpath=($HOME/.docker/completions $fpath)
autoload -Uz compinit
# Rebuild the dump at most once a day; otherwise skip the slow security scan.
if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi
zstyle ':completion:*' menu select
# Case-insensitive completion (e.g. `cd github` -> Github).
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# --- Aliases ---
alias g=git
alias n=npm
alias vi=nvim
alias gs='g s'
alias cat='bat'
alias l='lsd --long --header --icon always'
alias la='lsd --long --header --icon always --all'
alias lg=lazygit
alias lad=lazydocker
alias cla=claude

# --- Prompt ---
eval "$(starship init zsh)"

# --- fzf (native integration: Ctrl-R history, Ctrl-T files, Alt-C cd) ---
command -v fzf >/dev/null && source <(fzf --zsh)

# --- z (directory jumping, same zsh-z used by oh-my-zsh) ---
[[ -f $HOME/.oh-my-zsh/plugins/z/z.plugin.zsh ]] && source $HOME/.oh-my-zsh/plugins/z/z.plugin.zsh

# --- nvm (lazy: only loaded the first time you run nvm/node/npm/npx/yarn) ---
# NVM_DIR must NOT point inside the Homebrew prefix: nvm's own brew caveat
# warns that upgrading or reinstalling the formula destroys every node version
# installed beneath it. So the scripts are sourced from the prefix, while the
# installed versions live in $HOME.
export NVM_DIR="$HOME/.nvm"
NVM_BREW="$BREW_PREFIX/opt/nvm"
for __nvm_cmd in nvm node npm npx yarn; do
  eval "${__nvm_cmd}() {
    unset -f nvm node npm npx yarn
    [[ -d \$NVM_DIR ]] || mkdir -p \"\$NVM_DIR\"
    [[ -s \"\$NVM_BREW/nvm.sh\" ]] && source \"\$NVM_BREW/nvm.sh\"
    # nvm ships a *bash* completion; zsh needs bashcompinit to read it, or it
    # errors with 'compdef: _comps: assignment to invalid subscript range'.
    if [[ -s \"\$NVM_BREW/etc/bash_completion.d/nvm\" ]]; then
      autoload -U +X bashcompinit && bashcompinit
      source \"\$NVM_BREW/etc/bash_completion.d/nvm\"
    fi
    ${__nvm_cmd} \"\$@\"
  }"
done
unset __nvm_cmd

# --- pyenv ---
if command -v pyenv 1>/dev/null 2>&1; then
  eval "$(pyenv init --path)"
  eval "$(pyenv init -)"
fi

# --- Machine-local overrides -----------------------------------------------
# Host-specific setup (work proxies, internal registries, extra PATH entries)
# belongs in ~/.zshrc.local, which is NOT in this repo. Sourced here, near the
# end, so it can override anything above it, but still before syntax
# highlighting -- which has to stay last. Set any ZSH_HIGHLIGHT_* options in
# the local file and they will still be picked up.
[[ -f $HOME/.zshrc.local ]] && source $HOME/.zshrc.local

# --- Syntax highlighting (must be sourced last) ---
[[ -f $HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
  source $HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh