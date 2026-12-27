# Login environment for the desktop session. greetd sources this file with /bin/sh before
# starting MangoWM (dms-greeter execs the session directly, without zsh), so everything the
# desktop and the apps it starts inherit is set here. Keep it POSIX sh.
# Terminals get the same values, and the rest, from config/zsh/.zshenv; keep the two in step.

# Bitwarden desktop's SSH agent, for GUI apps that use SSH or sign git commits
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"

# User commands: mac-shortcut (MangoWM's Alt shortcuts), game (Steam launch options)
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
