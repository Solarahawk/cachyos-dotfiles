# Login environment for the desktop session. greetd sources this file with /bin/sh before
# starting MangoWM (dms-greeter execs the session directly, without zsh), so everything the
# desktop and the apps it starts inherit is set here. Keep it POSIX sh.
# Terminals get the same values, and the rest, from config/zsh/.zshenv; keep the two in step.

# OpenSSH's agent (ssh-agent.socket user unit), for GUI apps that use SSH or sign git
# commits; KeePassXC adds the GitHub key to it when the database unlocks
export SSH_AUTH_SOCK="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/ssh-agent.socket"

# Qt apps (Dolphin and the like) take their style and colors from qt6ct. DMS's
# "Apply Qt colors" followed by dms-qt-colors (home/.local/bin) points qt6ct and
# kdeglobals at the colors DMS generates from its theme (Monokai Charcoal Ember).
export QT_QPA_PLATFORMTHEME=qt6ct

# User commands: mac-shortcut (MangoWM's Alt shortcuts), game (Steam launch options)
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
