# Aliases (interactive shells). Replacements only apply when the tool is installed.

(( $+commands[eza] )) && alias ls="eza --icons --colour=always"
(( $+commands[bat] )) && alias cat="bat"

alias nn='cd "$OBSIDIAN_PATH" && nvim'
alias pandoc-default='pandoc --defaults=$XDG_CONFIG_HOME/pandoc/defaults.yaml'
