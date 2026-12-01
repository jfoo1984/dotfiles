
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias .....="cd ../../../.."

alias zshr="omz reload"
alias omzr="omz reload"

command -v bat >/dev/null 2>&1 && alias cat="bat"

# Shortcuts
[[ "$OSTYPE" == darwin* ]] && alias o="open ."
command -v code >/dev/null 2>&1 && alias c="code"

# codecrafters
alias cct="codecrafters test"
alias ccs="codecrafters submit"

# fzf open files
alias preview="fzf --preview 'bat --color \"always\" {}'"

# git
alias gdf='gd'
alias gcn='gc --no-verify'
alias gpf='gpf!'
alias gpn='gp --no-verify'
alias gpfn='gpf --no-verify'
alias gmr='gm'
alias gcopl="gco -- package-lock.json"
alias gcot="gco --theirs"

# File size (BSD stat on macOS, GNU stat elsewhere)
if [[ "$OSTYPE" == darwin* ]]; then
  alias fs="stat -f \"%z bytes\""
else
  alias fs="stat -c \"%s bytes\""
fi

# ncdu - replace du
command -v ncdu >/dev/null 2>&1 && alias du="ncdu --color dark -rr -x --exclude .git --exclude node_modules"

# prettyping
command -v prettyping >/dev/null 2>&1 && alias ping='prettyping --nolegend'

# python
alias curvenv="echo $VIRTUAL_ENV"
alias exitvenv="deactivate"

# top (macOS needs sudo for full process info, Linux does not)
if [[ "$OSTYPE" == darwin* ]]; then
  alias top="sudo htop"
elif command -v htop >/dev/null 2>&1; then
  alias top="htop"
fi

# install global deps
alias globaldeps="~/shell_scripts/install_global_deps.sh"

# opencode
alias oc="opencode"
