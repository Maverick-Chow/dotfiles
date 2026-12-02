# Environment for every zsh (interactive or not). Loaded via ~/.zshenv, or directly by
# child shells that inherit ZDOTDIR.
# Keep it fast: no subprocesses here.

# XDG: CLI tools (superfile, lazygit) use ~/.config instead of ~/Library/Application Support
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

# Editor: anything that opens a file for editing (git, crontab, claude's ctrl-o v) uses nvim
export EDITOR="nvim"
export VISUAL="nvim"

# Notes: iCloud vault on the Mac, git clone of My-Notes-Backup elsewhere
if [[ "$OSTYPE" == darwin* ]]; then
  export OBSIDIAN_PATH="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/Maverick's Obsidian Vault"
else
  export OBSIDIAN_PATH="$HOME/notes"
fi

# Homebrew (what `brew shellenv` sets, minus PATH, which path.zsh handles)
for prefix in /opt/homebrew /home/linuxbrew/.linuxbrew; do
  if [[ -x "$prefix/bin/brew" ]]; then
    export HOMEBREW_PREFIX="$prefix"
    export HOMEBREW_CELLAR="$prefix/Cellar"
    export HOMEBREW_REPOSITORY="$prefix"
    [[ "$prefix" == /home/linuxbrew/* ]] && export HOMEBREW_REPOSITORY="$prefix/Homebrew"
    break
  fi
done
unset prefix

source "$ZDOTDIR/path.zsh"

# Secrets (API keys etc.) live outside the repo in one file: ~/.config/secrets/env.zsh (chmod 600)
[[ -r "$XDG_CONFIG_HOME/secrets/env.zsh" ]] && source "$XDG_CONFIG_HOME/secrets/env.zsh"
