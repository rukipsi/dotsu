#!/usr/bin/env bash
set -euo pipefail

# SETUP: Import shared utilities
source "$(dirname "${BASH_SOURCE[0]}")/../../../lib/utils.sh"

# LOGIC: Prevent execution as the root user
deny_root

# IO: Install required dependencies
await "Installing fcitx5-mozc dependency" sudo pacman -S --needed --noconfirm fcitx5-mozc

# IO: Prepare target directories
mkdir -p "$HOME/.config"/{fcitx5/conf,hypr/user/setup}

# IO: Seed configuration files
[[ -f "$HOME/.config/fcitx5/profile" ]] || cp "$DOTSU_DIR/user/setup/ime/config/profile" "$HOME/.config/fcitx5/profile"
[[ -f "$HOME/.config/fcitx5/config" ]] || cp "$DOTSU_DIR/user/setup/ime/config/config" "$HOME/.config/fcitx5/config"
[[ -f "$HOME/.config/fcitx5/conf/quickphrase.conf" ]] || cp "$DOTSU_DIR/user/setup/ime/config/quickphrase.conf" "$HOME/.config/fcitx5/conf/quickphrase.conf"

# IO: Link Hyprland modular configuration
ln -sf "$DOTSU_DIR/user/setup/ime/config/ime.lua" "$HOME/.config/hypr/user/setup/ime.lua"

# SETUP: Reload running Fcitx5 daemon
fcitx5-remote -r 2>/dev/null || true

# LOG: Print completion status
log_success "Japanese IME configured successfully"
