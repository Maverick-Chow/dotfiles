# Login shells (every new terminal tab on macOS). Runs after /etc/zprofile.

# path_helper in /etc/zprofile just reordered PATH; put ours back in front
source "$ZDOTDIR/path.zsh"

# Java: resolved once per login (it spawns a process), inherited by everything after
[[ -x /usr/libexec/java_home ]] && export JAVA_HOME="$(/usr/libexec/java_home 2>/dev/null)"
