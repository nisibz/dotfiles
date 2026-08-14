# dotfiles

Managed with [chezmoi](https://chezmoi.io). Cross-platform: macOS (brew), Arch (pacman/yay), Ubuntu (apt).

## New machine setup

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b $HOME/.local/bin
chezmoi init --apply git@github.com:nisibz/dotfiles.git
```

The first `apply` also runs `run_once_before_10-packages.sh.tmpl` which installs
packages for the detected OS and sets zsh as the default shell (needs sudo).

## Daily workflow

```sh
cz diff                 # what would change in $HOME
cz apply                # deploy changes from this repo to $HOME
cz edit ~/.zshrc        # edit a managed file in the source dir, then cz apply
cz re-add               # pull per-machine edits back into the repo
cz update               # pull + apply (when repo changed elsewhere)
```

`cz` is aliased to `chezmoi` in `.zshrc`.

## Layout

- `dot_*` files/dirs — chezmoi source state, deployed to `$HOME`
- `Brewfile` — macOS packages (brews + ghostty cask)
- `run_once_before_10-packages.sh.tmpl` — per-OS package installer
- `.chezmoiignore` — repo files never deployed (README, Brewfile, MYNT/, silakka54/, ...)
- `.gitignore` — per-machine runtime state never committed (opencode node_modules, herdr runtime, `.env`)
- `MYNT/`, `silakka54/` — reference configs, kept in git only

## Secrets

`~/.env` (sourced by `.zshrc`, git-ignored) and `~/.claude/profiles/.env.*` live
outside this repo. Copy from your password manager on a new machine.
