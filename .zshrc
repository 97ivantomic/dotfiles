# nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# case-insensitive tab completion
autoload -Uz compinit && compinit
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# https://github.com/Aloxaf/fzf-tab
source "$HOMEBREW_PREFIX/share/fzf-tab/fzf-tab.zsh"

# git branch in prompt
autoload -Uz vcs_info add-zsh-hook
add-zsh-hook precmd vcs_info
zstyle ':vcs_info:git:*' formats ' (%b)'
setopt PROMPT_SUBST
PROMPT='%F{green}%~%F{yellow}${vcs_info_msg_0_}%f %# '

# cd by typing a directory name, e.g. `..`
setopt AUTO_CD

# history
HISTSIZE=5000
SAVEHIST=5000
setopt INC_APPEND_HISTORY_TIME HIST_IGNORE_DUPS HIST_IGNORE_SPACE EXTENDED_HISTORY

# `r` re-runs a history entry without confirmation
disable r

# https://github.com/junegunn/fzf
source <(fzf --zsh)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# editor
export VISUAL=nvim EDITOR=nvim

# edit the command line in $VISUAL
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line
bindkey -M vicmd '^X^E' edit-command-line

# aliases
alias v="nvim"
alias vi="nvim"
alias vim="nvim"
alias vv='nvim -c "lua require(\"persistence\").load()"'

alias l="eza -a --icons --group-directories-first"
alias la="eza -la --git --icons --group-directories-first"
alias lt="eza -T -L 2 -a --icons --git-ignore --ignore-glob=.git"
alias -- -="cd -"

alias gti="git"
alias gl="git l"
alias gs="git s"
alias gd="git d"

alias cla="claude"
alias clac="claude --continue"
alias clar="claude --resume"

alias cod="codex"
alias codc="codex resume --last"
alias codr="codex resume"

alias ap="ansible-playbook"

# functions
o() {
  open "${@:-.}"
}

g() {
  if [[ $# -gt 0 ]]; then
    git "$@"
    return
  fi
  git s
}
compdef g=git

# Tab completion for git aliases that run shell commands: zsh can't see which git command they wrap, so it would
# offer filenames. It completes `git <name>` with a function named _git-<name> when one exists.
_git-sw() { _git-switch }
_git-bd() { __git_branch_names }
_git-bdpd() { __git_branch_names }
_git-pd() { __git_remote_branch_names_noprefix }

# https://github.com/ajeetdsouza/zoxide
eval "$(zoxide init zsh)"
