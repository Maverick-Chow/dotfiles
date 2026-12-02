# The one place PATH is set. When an installer says "add X to your PATH", add it here.
#
# Sourced from .zshenv (every shell) and again from .zprofile: on macOS, /etc/zprofile runs
# path_helper between the two, which pushes /usr/bin etc. back in front of these entries.

typeset -U path  # no duplicates; re-adding an entry moves it to the front

# first entry wins
path=(
  "$HOME/.local/bin"
  "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/rustup/bin"  # rustup proxies (brew's rustup is keg-only)
  "$HOME/.cargo/bin"                        # cargo-installed tools
  "$HOME/.ghcup/bin" "$HOME/.cabal/bin"     # Haskell (ghcup)
  "${HOMEBREW_PREFIX:-/opt/homebrew}/bin" "${HOMEBREW_PREFIX:-/opt/homebrew}/sbin"
  $path
  "$HOME/.config/.foundry/bin"              # Foundry (Solidity)
  "$HOME/Library/Application Support/JetBrains/Toolbox/scripts"
)

# drop directories that don't exist on this machine
path=(${^path}(N-/))
