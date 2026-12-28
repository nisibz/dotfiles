# dotfiles (WSL / Windows)

Personal WSL setup for zsh, Starship, Neovim (LazyVim) and git, managed with
[chezmoi](https://chezmoi.io). Tools are installed with
[mise](https://mise.jdx.dev) from `dot_config/mise/config.toml`.

## New machine (fresh WSL Ubuntu)

```sh
# 1) Install chezmoi
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"

# 2) Clone and apply this repo (public HTTPS, no SSH key needed)
chezmoi init --apply --branch windows-wsl https://github.com/nisibz/dotfiles.git

# 3) Open a new shell (or restart WSL) so zsh loads the new config
exec zsh
```

`chezmoi init --apply` triggers two scripts:

1. `run_once_before_10-bootstrap.sh` (before files are applied)
   - apt packages: `zsh`, `git`, `curl`, `unzip`, `tar`, `xz-utils`, `build-essential`
   - installs `mise` into `~/.local/bin`
   - clones `~/.oh-my-zsh` (plugins `git`, `docker`, `docker-compose` are sourced)
   - clones zsh plugins into `~/.zsh/plugins`: `zsh-completions`, `fzf-tab`,
     `zsh-autosuggestions`, `zsh-syntax-highlighting`
   - sets zsh as the login shell
2. `run_once_after_20-mise-install.sh` (after files are applied)
   - runs `mise install` to install the pinned versions in
     `~/.config/mise/config.toml` (bun, node, uv, neovim, starship, eza, bat,
     fzf, zoxide, ripgrep, fd, lazygit, gh, tree-sitter)

First launch of Neovim installs LazyVim plugins from `lazy-lock.json`.

## Manual steps (once per machine, not automated)

- **Docker Desktop (Windows):** install and enable WSL integration for this distro.
- **Nerd Font (Windows):** install a Nerd Font for terminal icons, then use it in
  Windows Terminal.
- **Clipboard (`win32yank.exe`):** download
  [win32yank](https://github.com/equalsraf/win32yank/releases) to
  `C:\Users\<you>\.local\bin\win32yank.exe` and make sure that folder is on the
  Windows `PATH`, so `win32yank.exe` is visible inside WSL.
- **Google Cloud SDK (optional):**
  `curl https://sdk.cloud.google.com | bash` then `exec zsh`.
- **Worktrunk `wt` (optional):** install Rust, then `cargo install worktrunk`.

## Layout

- `dot_zshrc` -> `~/.zshrc`
- `dot_gitconfig` -> `~/.gitconfig`
- `dot_config/starship.toml` -> `~/.config/starship.toml`
- `dot_config/mise/config.toml` -> `~/.config/mise/config.toml`
- `dot_config/nvim/` -> `~/.config/nvim/`

## Daily use

```sh
mise up              # update/install tools from the mise config
mise ls              # show installed tools and versions
chezmoi diff         # preview dotfile changes
chezmoi apply        # apply dotfile changes
```

After editing `~/.config/mise/config.toml` in the repo, run `mise install`.
