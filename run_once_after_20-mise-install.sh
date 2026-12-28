#!/usr/bin/env bash
# Runs after the dotfiles (including ~/.config/mise/config.toml) are applied.
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"

if ! command -v mise >/dev/null 2>&1; then
  echo "ERROR: mise not found in ~/.local/bin. Re-run the bootstrap script." >&2
  exit 1
fi

mise install
mise reshim
echo "mise tools installed:"
mise ls --installed
