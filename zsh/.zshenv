# Read by every zsh before anything else; points zsh at ~/.config/zsh, where all config lives:
#   .zshenv          environment variables + secrets  (every shell)
#   path.zsh         PATH, the only place it's set    (every shell, re-applied for login shells)
#   .zprofile        login shells
#   .zshrc           interactive shells (+ aliases.zsh, functions.zsh)
# Child shells inherit ZDOTDIR and read ~/.config/zsh/.zshenv directly.
export ZDOTDIR="$HOME/.config/zsh"
source "$ZDOTDIR/.zshenv"
