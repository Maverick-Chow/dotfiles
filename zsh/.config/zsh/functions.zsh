# Shell functions (interactive shells).

# yazi: cd into the directory yazi was in when it exits
y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# superfile: rose pine moon/dawn to match macOS dark/light mode
# (spf only reads its theme at startup, so pick it here and pass a generated config)
spf() {
  local theme=rose-pine-moon cfg="$XDG_CACHE_HOME/superfile/config.toml"
  if [[ "$OSTYPE" == darwin* ]]; then
    theme=rose-pine-dawn
    defaults read -g AppleInterfaceStyle &>/dev/null && theme=rose-pine-moon
  fi
  mkdir -p "${cfg:h}"
  # theme goes first: appended at the end it would land inside the config's last [table]
  { echo "theme = \"$theme\""; grep -v '^theme *=' "$XDG_CONFIG_HOME/superfile/config.toml"; } > "$cfg"
  command spf -c "$cfg" "$@"
}

# Sketchybar timer (macOS: BSD date -v). The bar's timer plugin reads these files.
#   timer [name] [minutes=25], timer_pause, timer_resume, timer_cancel
if [[ "$OSTYPE" == darwin* ]]; then
  _TIMER_FILE=/tmp/sketchybar_timer
  _TIMER_PAUSED=/tmp/sketchybar_timer_paused

  timer() {
    printf "%s\n%s" "$(date -v +${2:-25}M +%s)" "${1:-Timer}" > $_TIMER_FILE
  }
  timer_pause() {
    local finish name
    { read -r finish; read -r name } < $_TIMER_FILE || return
    printf "%s\n%s\npaused" "$(( finish - $(date +%s) ))" "$name" > $_TIMER_PAUSED
    rm $_TIMER_FILE
  }
  timer_resume() {
    local remaining name
    { read -r remaining; read -r name } < $_TIMER_PAUSED || return
    printf "%s\n%s" "$(date -v +${remaining}S +%s)" "$name" > $_TIMER_FILE
    rm $_TIMER_PAUSED
  }
  timer_cancel() { rm -f $_TIMER_FILE $_TIMER_PAUSED; }
fi
