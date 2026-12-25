#!/usr/bin/env bash
set -euo pipefail

# SETUP: Import shared utilities
source "$(dirname "${BASH_SOURCE[0]}")/../../../lib/utils.sh"

# SETUP: Define configurable parameters
readonly -a WORKSPACE_DIRS=(
	"DOCUMENTS"
	"DOWNLOADS"
	"INBOX"
	"PROJECTS"
	"SCREENSHOTS"
)

# LOGIC: Prevent execution as the root user
deny_root

# IO: Migrate legacy directories to XDG locations
mkdir -p "$HOME/.config/git" "$HOME/.local/share" "$HOME/.cache"
[[ ! -f "$HOME/.gitconfig" || -e "$HOME/.config/git/config" ]] || mv "$HOME/.gitconfig" "$HOME/.config/git/config"
[[ ! -d "$HOME/.gnupg" || -e "$HOME/.local/share/gnupg" ]] || mv "$HOME/.gnupg" "$HOME/.local/share/gnupg"
[[ ! -d "$HOME/.cargo" || -e "$HOME/.local/share/cargo" ]] || mv "$HOME/.cargo" "$HOME/.local/share/cargo"
[[ ! -d "$HOME/.pki" || -e "$HOME/.local/share/pki" ]] || mv "$HOME/.pki" "$HOME/.local/share/pki"
[[ ! -d "$HOME/.dotnet" || -e "$HOME/.local/share/dotnet" ]] || mv "$HOME/.dotnet" "$HOME/.local/share/dotnet"
[[ ! -d "$HOME/.nuget" || -e "$HOME/.cache/NuGetPackages" ]] || mv "$HOME/.nuget" "$HOME/.cache/NuGetPackages"
[[ ! -d "$HOME/.npm" || -e "$HOME/.cache/npm" ]] || mv "$HOME/.npm" "$HOME/.cache/npm"

# IO: Prepare system config, data, state, and cache directories
mkdir -p "$HOME/.local/bin" "$HOME/.config/npm"
mkdir -p "$HOME/.local/state"/{bash,less,node,npm/logs,python,sqlite}
mkdir -p "$HOME/.local/share"/{applications,npm,pki,python,wineprefixes}
mkdir -p "$HOME/.cache"/{npm,nv,python}
mkdir -p -m 700 "$HOME/.local/share/gnupg"

# IO: Prepare personal workspace directories
mkdir -p "${WORKSPACE_DIRS[@]/#/$HOME/}" "$HOME/.local/share/documents"

# IO: Link user configurations
ln -sf "$DOTSU_DIR/user/setup/xdg/config/user-dirs.dirs" "$HOME/.config/user-dirs.dirs"
ln -sf "$DOTSU_DIR/user/setup/xdg/config/npmrc" "$HOME/.config/npm/npmrc"

# IO: Clear previously managed desktop entries
hidden_entry=$'[Desktop Entry]\nType=Application\nNoDisplay=true'
for file in "$HOME/.local/share/applications/"*.desktop; do
	[[ -f "$file" ]] || continue
	if [[ "$(<"$file")" == "$hidden_entry" ]]; then
		rm -f "$file"
	fi
done

# IO: Suppress unwanted desktop entries
if [[ -f "$DOTSU_DIR/user/setup/xdg/config/hidden-apps.conf" ]]; then
	while IFS= read -r app || [[ -n "$app" ]]; do
		[[ -z "$app" || "$app" =~ ^[[:space:]]*# ]] && continue
		printf '%s\n' "$hidden_entry" >"$HOME/.local/share/applications/$app"
	done <"$DOTSU_DIR/user/setup/xdg/config/hidden-apps.conf"
fi

# SETUP: Refresh hyprlauncher cache and daemon
if pkill -x hyprlauncher 2>/dev/null; then
	(hyprlauncher -d &>/dev/null &)
fi

# WRAP: Remove leftover legacy dotfiles and cache
rm -rf "$HOME"/{.cargo,.dotnet,.gitconfig,.gnupg,.lesshst,.node_repl_history,.npm,.npmrc,.nuget,.nv,.pki,.python_history,.sqlite_history}

# WRAP: Remove empty default Linux directories
rmdir "$HOME"/{Desktop,Downloads,Music,Pictures,Public,Templates,Videos} 2>/dev/null || true

# LOG: Print completion status
log_success "XDG environment configured successfully"
