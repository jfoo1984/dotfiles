#!/usr/bin/env bash
# Set up the dotfiles on an Ubuntu machine, such as the dev VM. This is the
# Linux counterpart of the Brewfile: it installs the tools, oh-my-zsh and its
# plugins, then runs ./sync.sh, which skips the macOS-only files on Linux.
#
# Safe to rerun. Each step does nothing when it is already done.
#
#   linux/install.sh             install everything, leave the login flow alone
#   linux/install.sh --handoff   also make interactive bash sessions start zsh
#
# The handoff is a block in ~/.bashrc, not `chsh`. Tools such as `sfctl dev-vm`
# run remote commands through the login shell and expect bash.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ZSH_DIR="$HOME/.oh-my-zsh"
ZSH_CUSTOM_DIR="$ZSH_DIR/custom"
HANDOFF_BEGIN="# >>> dotfiles zsh handoff >>>"
HANDOFF_END="# <<< dotfiles zsh handoff <<<"

step() { printf '\n==> %s\n' "$*"; }

install_apt_packages() {
  step "apt packages"
  # kitty-terminfo: without it, ssh from kitty (TERM=xterm-kitty) leaves zsh
  # unable to redraw the line, so typed characters echo several times.
  local pkgs=(zsh rsync ncdu prettyping kitty-terminfo) missing=() pkg
  for pkg in "${pkgs[@]}"; do
    dpkg -s "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
  done
  if [ "${#missing[@]}" -eq 0 ]; then
    echo "already installed: ${pkgs[*]}"
    return
  fi
  sudo apt-get install -y "${missing[@]}"
}

# mise installs prebuilt binaries into the home directory, so no sudo and the
# tools keep their upstream names (apt calls bat "batcat" and fd "fdfind").
install_mise_tools() {
  step "mise tools"
  command -v mise >/dev/null 2>&1 || { echo "mise is not installed" >&2; exit 1; }
  mise use -g bat eza fd fzf zoxide ripgrep jq starship helix github:so-fancy/diff-so-fancy
}

# The shared git config names hx as the editor and diff-so-fancy as the pager.
# Only zsh activates mise, so plain bash and agent shells cannot see mise's
# directories. A wrapper in ~/.local/bin, which is on PATH everywhere, fixes
# that without putting mise's shims in front of the repo's own tool versions.
link_mise_wrappers() {
  step "wrappers in ~/.local/bin"
  mkdir -p "$HOME/.local/bin"
  local tool
  for tool in hx diff-so-fancy; do
    printf '#!/bin/sh\nexec mise exec -- %s "$@"\n' "$tool" >"$HOME/.local/bin/$tool"
    chmod +x "$HOME/.local/bin/$tool"
    echo "wrote: ~/.local/bin/$tool"
  done
}

clone_if_missing() {
  local url=$1 dest=$2
  if [ -d "$dest/.git" ]; then
    echo "present: $dest"
  else
    git clone --depth 1 --quiet "$url" "$dest"
    echo "cloned:  $dest"
  fi
}

install_oh_my_zsh() {
  step "oh-my-zsh and plugins"
  clone_if_missing https://github.com/ohmyzsh/ohmyzsh "$ZSH_DIR"
  mkdir -p "$ZSH_CUSTOM_DIR/plugins"
  clone_if_missing https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM_DIR/plugins/zsh-autosuggestions"
  clone_if_missing https://github.com/zsh-users/zsh-history-substring-search "$ZSH_CUSTOM_DIR/plugins/zsh-history-substring-search"
  clone_if_missing https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM_DIR/plugins/zsh-syntax-highlighting"
  clone_if_missing https://github.com/jeffreytse/zsh-vi-mode "$ZSH_CUSTOM_DIR/plugins/zsh-vi-mode"
  clone_if_missing https://github.com/TamCore/autoupdate-oh-my-zsh-plugins "$ZSH_CUSTOM_DIR/plugins/autoupdate"
}

# ~/.gitconfig stays machine-local (it holds the credential helper), so the
# shared settings come in through include.path instead of a copied file.
link_shared_gitconfig() {
  step "shared git config"
  local shared="$HOME/shell_scripts/gitconfig.shared"
  if git config --global --get-all include.path | grep -qxF "$shared"; then
    echo "already included: $shared"
  else
    git config --global --add include.path "$shared"
    echo "included: $shared"
  fi
}

sync_dotfiles() {
  step "sync dotfiles into $HOME"
  "$REPO_DIR/sync.sh" --force
}

enable_zsh_handoff() {
  step "zsh handoff in ~/.bashrc"
  if grep -qxF "$HANDOFF_BEGIN" "$HOME/.bashrc"; then
    echo "already enabled"
    return
  fi
  # Interactive shells only: ~/.bashrc returns early for `ssh host cmd` and
  # scripts, and the BASH_EXECUTION_STRING test covers `ssh -t host cmd`, which
  # has a terminal but is not interactive. Set NOZSH=1 to stay in bash.
  # The block goes at the end, after the early return, and the checks make sure
  # a missing zsh or ~/.zshrc can never lock a session out.
  cat >>"$HOME/.bashrc" <<EOF

$HANDOFF_BEGIN
if [[ \$- == *i* && -z "\${NOZSH:-}" && -z "\${BASH_EXECUTION_STRING:-}" && -z "\${ZSH_VERSION:-}" ]] \\
  && command -v zsh >/dev/null 2>&1 && [ -f "\$HOME/.zshrc" ]; then
  exec zsh
fi
$HANDOFF_END
EOF
  echo "enabled (set NOZSH=1 to stay in bash)"
}

install_apt_packages
install_mise_tools
link_mise_wrappers
install_oh_my_zsh
sync_dotfiles
link_shared_gitconfig

if [ "${1:-}" = "--handoff" ]; then
  enable_zsh_handoff
else
  echo
  echo "Skipped the zsh handoff. Run with --handoff to start zsh from bash sessions."
fi
