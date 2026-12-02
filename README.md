# dotfiles

My macOS (and minimal remote-machine) config, managed with [GNU Stow](https://www.gnu.org/software/stow/).
Each top-level folder is a package whose contents mirror `$HOME`, e.g. `nvim/.config/nvim/init.lua` is linked to `~/.config/nvim/init.lua`.

## Install

```sh
git clone git@github.com:Maverick-Chow/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh            # mac on macOS, remote elsewhere
```

| Profile | What it does |
|---|---|
| `./install.sh mac` | Installs Homebrew and the [Brewfile](homebrew/.config/homebrew/Brewfile), links every package, links the AeroHUD spoon, creates the secrets file |
| `./install.sh remote` | Links `zsh git nvim tmux starship` only (falls back to plain symlinks if stow isn't installed) |
| `SKIP_BREW=1 ./install.sh mac` | Re-links without running `brew bundle` |

Re-running is safe. Remote machines are assumed to be bare with possibly old software: nvim switches itself to minimal mode there (see below), and every shell tool is skipped if it isn't installed.

## Packages

| Package | Config for |
|---|---|
| `zsh` | Shell: `~/.zshenv` + `~/.config/zsh/` |
| `git` | `~/.config/git/` (identity, Imperial identity for `~/Desktop/002_Education/00_IC/**`, global ignore) |
| `nvim` | Neovim (full on the Mac, minimal on remotes) |
| `tmux` | tmux; plugins are installed by tpm into `~/.local/share/tmux/plugins` |
| `starship` | Prompt |
| `ghostty` | Terminal |
| `aerospace` | Tiling window manager |
| `sketchybar` | Menu bar |
| `hammerspoon` | Hammerspoon, which runs [AeroHUD](https://github.com/Maverick-Chow/AeroHUD) (the spoon lives in its own repo) |
| `leaderkey`, `linearmouse` | Leader Key launcher, LinearMouse |
| `rex`, `sesh`, `superfile`, `lazygit`, `pandoc` | Misc tools |
| `homebrew` | The Brewfile |

Not tracked on purpose: Raycast (`~/.config/raycast/config.json` holds auth tokens; use Raycast's own settings export), app state files, and secrets.

## Conventions

### Environment variables, PATH, secrets

`~/.zshenv` only sets `ZDOTDIR=~/.config/zsh`; everything else is there:

| File | Runs for | Holds |
|---|---|---|
| `.zshenv` | every zsh | environment variables, loads `path.zsh` and the secrets file |
| `path.zsh` | every zsh, again in login shells | **all** PATH entries, in one list |
| `.zprofile` | login shells | re-applies PATH (macOS's `path_helper` reorders it), `JAVA_HOME` |
| `.zshrc` | interactive shells | history, tool init (fzf, zoxide, starship), loads `aliases.zsh` and `functions.zsh` |

- **New PATH entry** (an installer says "add X to your PATH"): add it to `path.zsh`. Missing directories are dropped automatically, so entries for tools a machine doesn't have are harmless.
- **Secrets** (API keys): `~/.config/secrets/env.zsh`, one `export NAME=value` per line, `chmod 600`. It is outside the repo and loaded by every shell.
- Installers that append to `~/.zshrc` or `~/.zprofile` have no effect (zsh reads `$ZDOTDIR`). The shell prints a warning when those files exist, so their lines can be moved into the right file.

### Neovim minimal mode

One config, two modes. Minimal mode loads only the colourscheme, statusline, telescope and tmux navigation (no LSP, completion, treesitter or notes) and keeps its plugin lockfile out of the repo. It is on automatically off macOS or on nvim < 0.10, and `NVIM_MINIMAL=1` / `NVIM_MINIMAL=0` forces it either way.

### Stow and folding

Packages are linked file by file (`--no-folding`), so `~/.config/<tool>` is a real folder and anything a tool writes there (state, caches, `.DS_Store`) stays out of the repo. `leaderkey` and `linearmouse` are the exception: those apps save by replacing the file, which would break a file symlink, so their whole folder is linked.

To link a single package by hand, run `stow <package>` from this folder (`.stowrc` supplies the target and `--no-folding`).

### Light/dark theme

Everything uses Rose Pine (Moon for dark, Dawn for light) and follows the macOS appearance: Ghostty natively, nvim via auto-dark-mode, tmux via `theme-sync.sh` (`client-*-theme` hooks), superfile through the `spf` wrapper in `functions.zsh`.
