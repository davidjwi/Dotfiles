#!/usr/bin/env bash
# Links these dotfiles into $HOME with GNU Stow.
#   macOS          -> Homebrew + Brewfile, then common/ and macos/ packages
#   dev container  -> common/ packages only (VS Code runs this automatically)
#   Linux desktop  -> common/ and linux/ packages
# Windows uses install.ps1 instead.
set -euo pipefail
cd "$(dirname "$0")"

COMMON=(zsh git vim nvim claude)

backup() {  # move real (non-stow) files out of the way so stow can link them
  local f p dest
  for f in .zshrc .bashrc .gitconfig .gitignore_global .vimrc .vim .config/nvim .claude/CLAUDE.md; do
    p="$HOME/$f"
    [ -L "$p" ] && continue
    # a directory made by stow holds only symlinks; back it up only if it has real files
    if [ -f "$p" ] || { [ -d "$p" ] && [ -n "$(find "$p" -type f -print -quit)" ]; }; then
      dest="$p.bak"
      [ -e "$dest" ] && dest="$p.bak.$(date +%Y%m%d%H%M%S)"
      echo "Backing up ~/$f -> ${dest#"$HOME"/}"
      mv "$p" "$dest"
    fi
  done
}

link() {  # link() <dir> <package>...
  local dir=$1; shift
  local p
  for p in "$@"; do
    stow --no-folding -d "$dir" -t "$HOME" --restow "$p"
    echo "Linked $dir/$p"
  done
}

if [ "$(uname)" = "Darwin" ]; then
  if ! command -v brew >/dev/null; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
  brew bundle --file=macos/Brewfile
  backup
  link common "${COMMON[@]}"
  link macos mise
elif [ -f /.dockerenv ] || [ -n "${REMOTE_CONTAINERS:-}" ] || [ -n "${CODESPACES:-}" ]; then
  if ! command -v stow >/dev/null; then
    sudo apt-get update && sudo apt-get install -y stow
  fi
  backup
  link common "${COMMON[@]}"
else
  backup
  link common "${COMMON[@]}"
  link linux bash
fi

echo "Done. Open a new terminal; run nvim once to let lazy.nvim and Mason install plugins."
