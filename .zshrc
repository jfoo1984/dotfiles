# region autoenv
export AUTOENV_ENABLE_LEAVE="true"
export AUTOENV_ENV_FILENAME=".autoenv"
export AUTOENV_ENV_LEAVE_FILENAME=".autoenv.leave"

# provides alias to setup an autoenv for virtualenvwrapper
source ~/shell_scripts/python/setup_autoenv_virtualenv.sh
# endregion autoenv

# ohmyzsh .zshrc template https://github.com/ohmyzsh/ohmyzsh/blob/master/templates/zshrc.zsh-template
# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME=""

# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/

zstyle ':omz:plugins:eza' 'git-status' yes
zstyle ':omz:plugins:eza' 'header' yes

# region virtualenvwrapper pre-load setup
# Set WORKON_HOME for virtualenvwrapper
export WORKON_HOME=$HOME/.virtualenvs

# Use asdf-managed Python for virtualenvwrapper
if command -v asdf >/dev/null && asdf which python >/dev/null 2>&1; then
  export VIRTUALENVWRAPPER_PYTHON="$(asdf which python)"
fi
# endregion virtualenvwrapper pre-load setup

# zsh-autosuggestions installation: https://github.com/zsh-users/zsh-autosuggestions/blob/master/INSTALL.md#oh-my-zsh
# zsh-history-substring-search: https://github.com/zsh-users/zsh-history-substring-search?tab=readme-ov-file#install
# zsh-syntax-highlighting: https://github.com/zsh-users/zsh-syntax-highlighting/blob/master/INSTALL.md#oh-my-zsh
# autoupdate-zsh-plugin: https://github.com/tamcore/autoupdate-oh-my-zsh-plugins?tab=readme-ov-file#install
plugins=(
  autoupdate
  brew
  aliases
  asdf
  bundler
  conda
  docker-compose
  eza
  fzf
  git
  python
  rails
  ruby
  starship
  zoxide
  zsh-autosuggestions
  zsh-history-substring-search
  zsh-interactive-cd
  zsh-syntax-highlighting
  zsh-vi-mode
  virtualenv
  virtualenvwrapper
)

# The macOS toolchain (Homebrew, asdf, Ruby/Rails, conda, virtualenvwrapper) is
# absent on Linux, where mise provides the tools. Drop those plugins there.
if [[ "$OSTYPE" != darwin* ]]; then
  plugins=(${plugins:#(brew|asdf|bundler|conda|rails|ruby|virtualenv|virtualenvwrapper)})
fi

# mise puts its tools (bat, eza, fd, fzf, zoxide, starship, hx, ...) on PATH. It
# has to run before oh-my-zsh, whose fzf, eza, zoxide and starship plugins
# look for those commands while they load.
command -v mise >/dev/null 2>&1 && eval "$(mise activate zsh)"

# Partial word acceptance of autosuggestion (zsh-vi-mode resets bindings, so use its hook)
zvm_after_init_commands+=('bindkey "\e[1;3C" forward-word')  # Option+Right

source $ZSH/oh-my-zsh.sh

# autoenv - mainly used to automatically activate and deactivate python virtual environments
command -v brew >/dev/null 2>&1 && source $(brew --prefix autoenv)/activate.sh

# Set language environment. A Linux box may not have en_US generated, and a
# missing locale makes child shells fall back to plain C and mangle UTF-8.
if [[ "$OSTYPE" == darwin* ]] || locale -a 2>/dev/null | grep -qi '^en_US\.utf-\{0,1\}8$'; then
  export LANG=en_US.UTF-8
fi

# region history config
# Save the history in your home directory as .zsh_history
export HISTFILE=$HOME/.zsh_history

# Set the history size to 1000 commands
export HISTSIZE=1000

# terminals maintain their own history until closed
unsetopt share_history

# Remove duplicates first when HISTSIZE is met
setopt hist_expire_dups_first

# If a command is issued multiple times in a row, ignore dupes
setopt hist_ignore_dups

# Allow editing the command before executing again
setopt hist_verify

# Do not add commands prefixed with a space to the history
setopt hist_ignore_space

# endregion history config

# zsh-history-substring-search up and down key bindings
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

export ZOXIDE_CMD_OVERRIDE="cd"

# region fzf file and folder completion
_fzf_compgen_path() {
    fd --hidden --exclude .git . "$1"
}

_fzf_compgen_dir() {
    fd --type=d --hidden --exclude .git . "$1"
}

# show directory tree or file preview when searching with fzf
_fzf_comprun() {
  local command=$1
  shift

  case "$command" in
    cd) fzf --preview 'eza --tree --color=always {} | head -200' "$@" ;;
    export|unset) fzf --preview "eval 'echo \$'{}" "$@" ;;
    ssh) fzf --preview 'dig {}' "$@" ;;
    cat|bat) fzf --preview 'bat -n --color=always {}' "$@" ;;
    *) fzf --preview '$HOME/shell_scripts/fzf-preview.sh {}' "$@" ;;
  esac
 }

# Load topic-specific files from ~/shell_scripts
for file in ~/shell_scripts/{aliases,apitokens,exports,extras,prompt}.sh; do
  [ -r "$file" ] && source "$file"
done
unset file
# endregion fzf file and folder completion

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
# __conda_setup="$('/opt/homebrew/Caskroom/miniconda/base/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
# if [ $? -eq 0 ]; then
#     eval "$__conda_setup"
# else
#     if [ -f "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh" ]; then
#         . "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh"
#     else
#         export PATH="/opt/homebrew/Caskroom/miniconda/base/bin:$PATH"
#     fi
# fi
# unset __conda_setup
# <<< conda initialize <<<
