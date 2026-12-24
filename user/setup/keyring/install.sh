#!/usr/bin/env bash
set -euo pipefail

# SETUP: Import shared utilities
source "$(dirname "${BASH_SOURCE[0]}")/../../../lib/utils.sh"

# LOGIC: Prevent execution as the root user
deny_root

# IO: Install required dependencies
await "Installing gnome-keyring dependency" sudo pacman -S --needed --noconfirm gnome-keyring

# IO: Prepare target directories
mkdir -p "$HOME/.config/hypr/user/setup"

# IO: Link Hyprland modular configuration
ln -sf "$DOTSU_DIR/user/setup/keyring/config/keyring.lua" "$HOME/.config/hypr/user/setup/keyring.lua"

# IO: Configure PAM login integration
pam_file="/etc/pam.d/login"
if ! grep -q "pam_gnome_keyring\.so" "$pam_file"; then
	sudo sed -i '/auth.*system-local-login/a -auth      optional     pam_gnome_keyring.so' "$pam_file"
	sudo sed -i '/session.*system-local-login/a -session   optional     pam_gnome_keyring.so auto_start' "$pam_file"
	sudo sed -i '/password.*system-local-login/a -password  optional     pam_gnome_keyring.so use_authtok' "$pam_file"
fi

# LOG: Print completion status
log_success "GNOME Keyring configured successfully"
