#!/usr/bin/env bash
# One-time machine bootstrap, run by chezmoi before the dotfiles are applied.
# Works on WSL Ubuntu and regular Ubuntu (desktop or server).
# Installs system packages, mise, oh-my-zsh and the zsh plugins used by .zshrc.
set -euo pipefail

log() { printf '\n==> %s\n' "$*"; }
export PATH="$HOME/.local/bin:$PATH"

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
else
  SUDO="sudo"
fi

log "System packages"
if command -v apt-get >/dev/null 2>&1; then
  $SUDO apt-get update -y
  $SUDO apt-get install -y --no-install-recommends \
    ca-certificates curl git unzip tar xz-utils build-essential zsh procps \
    wl-clipboard xclip
elif command -v brew >/dev/null 2>&1; then
  brew install zsh git curl
else
  echo "WARNING: unsupported package manager. Install zsh, git and curl manually." >&2
fi

log "Cache directories"
mkdir -p "$HOME/.cache" "$HOME/.local/bin"

log "mise"
if ! command -v mise >/dev/null 2>&1; then
  curl -fsSL https://mise.run | sh
fi
"$HOME/.local/bin/mise" --version

log "oh-my-zsh (plugins: git, docker, docker-compose)"
if [ ! -d "$HOME/.oh-my-zsh/.git" ]; then
  git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
fi

log "zsh plugins"
mkdir -p "$HOME/.zsh/plugins"
clone_plugin() {
  local name="$1" url="$2"
  if [ -d "$HOME/.zsh/plugins/$name/.git" ]; then
    git -C "$HOME/.zsh/plugins/$name" pull --ff-only --quiet || true
  else
    git clone --depth=1 "$url" "$HOME/.zsh/plugins/$name"
  fi
}
clone_plugin zsh-completions https://github.com/zsh-users/zsh-completions.git
clone_plugin fzf-tab https://github.com/Aloxaf/fzf-tab.git
clone_plugin zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions.git
clone_plugin zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting.git

log "Default shell -> zsh"
ZSH_BIN="$(command -v zsh || true)"
CURRENT_USER="$(id -un)"
if [ -n "$ZSH_BIN" ] && [ "$(getent passwd "$CURRENT_USER" | cut -d: -f7)" != "$ZSH_BIN" ]; then
  $SUDO chsh -s "$ZSH_BIN" "$CURRENT_USER" || \
    echo "NOTE: could not change the login shell automatically. Run: chsh -s $ZSH_BIN"
fi

echo
echo "Bootstrap finished."
