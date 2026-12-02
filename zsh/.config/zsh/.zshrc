# Interactive shells. Environment and PATH come from .zshenv / path.zsh.

# /etc/zshrc points history into $ZDOTDIR; keep it in its usual place
HISTFILE="$HOME/.zsh_history"

source "$ZDOTDIR/aliases.zsh"
source "$ZDOTDIR/functions.zsh"

# Tools (each skipped if not installed, e.g. on a bare remote machine)
(( $+commands[fzf] ))      && source <(fzf --zsh)
(( $+commands[zoxide] ))   && eval "$(zoxide init zsh)"
(( $+commands[starship] )) && eval "$(starship init zsh)"

# zsh only reads its startup files from $ZDOTDIR, so lines an installer appends to ~/.zshrc or
# ~/.zprofile are silently ignored; flag them so they get moved into path.zsh / .zshenv
for f in ~/.zshrc ~/.zprofile ~/.zlogin; do
  [[ -e $f ]] && print -P "%F{yellow}dotfiles:%f $f is ignored (config lives in \$ZDOTDIR); move what you need into $ZDOTDIR and delete it"
done
unset f
