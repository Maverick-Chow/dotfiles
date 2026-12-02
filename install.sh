#!/usr/bin/env bash
# Set up (or re-link) the dotfiles. Safe to re-run.
#
#   ./install.sh            profile picked from the OS: mac on macOS, remote elsewhere
#   ./install.sh mac        Homebrew + Brewfile, link everything, AeroHUD spoon, secrets file
#   ./install.sh remote     link the minimal set (zsh, git, nvim, tmux, starship)
#   SKIP_BREW=1 ./install.sh mac   only re-link, don't run brew bundle
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
profile="${1:-$([[ "$(uname)" == Darwin ]] && echo mac || echo remote)}"

# Packages are linked file by file (--no-folding), so files an app or tool writes next to
# its config (state, caches, .DS_Store) stay out of the repo...
mac_packages=(zsh git nvim tmux starship sesh ghostty aerospace sketchybar hammerspoon superfile
  pandoc lazygit rex homebrew)
# ...except apps that save their config by replacing the file (atomic write), which would turn
# a file symlink back into a plain copy; those get their whole folder linked instead
mac_folded_packages=(leaderkey linearmouse)
remote_packages=(zsh git nvim tmux starship)

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }

# link_package <package> [fold]
link_package() {
  local pkg="$1" fold="${2:-}"
  if have stow; then
    local args=(--dir="$DOTFILES" --target="$HOME" --restow --ignore='\.DS_Store')
    [[ "$fold" == fold ]] || args+=(--no-folding)
    # run from / so the repo's .stowrc (for manual use, always --no-folding) isn't read
    (cd / && stow "${args[@]}" "$pkg")
  else
    # bare machines without stow: plain per-file symlinks, backing up anything in the way
    (cd "$DOTFILES/$pkg" && find . -type f ! -name .DS_Store) | while read -r f; do
      f="${f#./}"
      local target="$HOME/$f"
      mkdir -p "$(dirname "$target")"
      if [[ -e "$target" && ! -L "$target" ]]; then
        warn "backing up $target to $target.bak"
        mv "$target" "$target.bak"
      fi
      ln -sfn "$DOTFILES/$pkg/$f" "$target"
    done
  fi
  info "linked $pkg"
}

setup_brew() {
  if ! have brew; then
    info "installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
  info "brew bundle"
  brew bundle --file "$DOTFILES/homebrew/.config/homebrew/Brewfile"
}

setup_aerohud() {
  # AeroHUD (Hammerspoon spoon used by aerospace.toml) lives in its own repo
  local spoon="$HOME/.hammerspoon/Spoons/AeroHUD.spoon"
  local repo="${AEROHUD_DIR:-$HOME/Desktop/001_Personal/Projects/AeroHUD}"
  [[ -e "$spoon" ]] && return
  [[ -d "$repo" ]] || git clone git@github.com:Maverick-Chow/AeroHUD.git "$repo" \
    || { warn "couldn't clone AeroHUD; aerospace's HUD calls will fail until it's installed"; return; }
  mkdir -p "$(dirname "$spoon")"
  ln -s "$repo/AeroHUD.spoon" "$spoon"
  info "linked AeroHUD.spoon"
}

setup_secrets() {
  local secrets="$HOME/.config/secrets/env.zsh"
  [[ -e "$secrets" ]] && return
  mkdir -p "$(dirname "$secrets")"
  chmod 700 "$(dirname "$secrets")"
  printf '%s\n' "# Secrets for every zsh (sourced by ~/.config/zsh/.zshenv). Not in any repo; keep chmod 600." \
    "# One 'export NAME=value' per line." > "$secrets"
  chmod 600 "$secrets"
  info "created $secrets (add API keys there)"
}

case "$profile" in
  mac)
    [[ -n "${SKIP_BREW:-}" ]] || setup_brew
    for p in "${mac_packages[@]}"; do link_package "$p"; done
    for p in "${mac_folded_packages[@]}"; do link_package "$p" fold; done
    setup_aerohud
    ;;
  remote)
    for p in "${remote_packages[@]}"; do link_package "$p"; done
    have zsh || warn "zsh isn't installed; the shell config needs it"
    ;;
  *)
    echo "usage: $0 [mac|remote]" >&2
    exit 1
    ;;
esac
setup_secrets

info "done ($profile). Open a new terminal to pick up the shell config."
