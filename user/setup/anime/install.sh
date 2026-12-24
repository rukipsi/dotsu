#!/usr/bin/env bash
set -euo pipefail

# SETUP: Import shared utilities
source "$(dirname "${BASH_SOURCE[0]}")/../../../lib/utils.sh"

# SETUP: Define configurable parameters
readonly ANIME_DIR="$HOME/ANIME"

# LOGIC: Prevent execution as the root user
deny_root

# IO: Install required dependencies
await "Installing qbittorrent and sqlite dependencies" sudo pacman -S --needed --noconfirm qbittorrent sqlite
await "Installing seanime dependency" paru -S --needed --noconfirm seanime-bin

# IO: Prepare target directories
mkdir -p "$ANIME_DIR" "$HOME/.config"/{hypr/user/setup,qBittorrent,Seanime/extensions}

# IO: Seed application configurations and extensions
[[ -f "$HOME/.config/qBittorrent/qBittorrent.conf" ]] || cp "$DOTSU_DIR/user/setup/anime/config/qBittorrent.conf" "$HOME/.config/qBittorrent/qBittorrent.conf"
[[ -f "$HOME/.config/Seanime/config.toml" ]] || cp "$DOTSU_DIR/user/setup/anime/config/config.toml" "$HOME/.config/Seanime/config.toml"
[[ -f "$HOME/.config/Seanime/extensions/nyaa.json" ]] || cp "$DOTSU_DIR/user/setup/anime/extensions/nyaa.json" "$HOME/.config/Seanime/extensions/nyaa.json"

# IO: Link Hyprland modular configuration
ln -sf "$DOTSU_DIR/user/setup/anime/config/anime.lua" "$HOME/.config/hypr/user/setup/anime.lua"

# IO: Seed Seanime database settings
pkill -x seanime || true
sed "s|{{ANIME_DIR}}|$ANIME_DIR|g" "$DOTSU_DIR/user/setup/anime/config/settings.sql" | sqlite3 "$HOME/.config/Seanime/seanime.db"

# UI: Prompt to launch background services
if [[ -n "${WAYLAND_DISPLAY:-}" ]] && prompt_confirm "Start qBittorrent and Seanime now?"; then
	(qbittorrent &>/dev/null &)
	(seanime &>/dev/null &)
	log_info "Seanime web interface: http://127.0.0.1:43211"
fi

# LOG: Print completion status
log_success "Anime and torrent environment configured successfully"
