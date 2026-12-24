# SETUP: Define XDG base directory specification
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"

# SETUP: Configure security and history paths
export GNUPGHOME="$XDG_DATA_HOME/gnupg"
export HISTFILE="$XDG_STATE_HOME/bash/history"
export LESSHISTFILE="$XDG_STATE_HOME/less/history"

# SETUP: Apply desktop appearance settings
export GTK_THEME="Adwaita:dark"

# SETUP: Prepend local binaries to system path
export PATH="$HOME/.local/bin:$PATH"

# SETUP: Import user configuration
[[ -f "$XDG_CONFIG_HOME/bash/user/.bash_profile" ]] && source "$XDG_CONFIG_HOME/bash/user/.bash_profile"

# SETUP: Import interactive shell configuration
[[ -f "$XDG_CONFIG_HOME/bash/.bashrc" ]] && source "$XDG_CONFIG_HOME/bash/.bashrc"

# SETUP: Start hyprland compositor on primary virtual terminal
if [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
	exec start-hyprland
fi
