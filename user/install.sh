#!/usr/bin/env bash
set -euo pipefail

# SETUP: Import shared utilities
source "$(dirname "${BASH_SOURCE[0]}")/../lib/utils.sh"

# LOGIC: Prevent execution as the root user
deny_root

# IO: Install user pacman packages
mapfile -t user_pkgs < <(grep -vE '^\s*#|^\s*$' "$DOTSU_DIR/user/packages/pkglist.txt")
((${#user_pkgs[@]} == 0)) || await "Installing user pacman packages" sudo pacman -S --needed --noconfirm "${user_pkgs[@]}"

# IO: Install user AUR packages
mapfile -t aur_user_pkgs < <(grep -vE '^\s*#|^\s*$' "$DOTSU_DIR/user/packages/aur-pkglist.txt")
((${#aur_user_pkgs[@]} == 0)) || await "Installing user AUR packages" paru -S --needed --noconfirm "${aur_user_pkgs[@]}"

# IO: Download user assets from latest GitHub release
if [[ ! -f "$DOTSU_DIR/user/.config/wallpapers/wallpaper.jpg" ]]; then
	await "Downloading user assets" bash -c "curl -sSfL 'https://github.com/rukipsi/dotsu/releases/latest/download/user.tar.gz' | tar -xzC '$DOTSU_DIR/user'"
fi

# IO: Prepare target directories
mkdir -p "$HOME/.local/bin" "$HOME/.config"/{bash/user,fnott/user,foot/user,hypr/user/setup,wallpapers}

# IO: Generate user configuration templates from examples
[[ -f "$DOTSU_DIR/user/.config/bash/.bash_profile" ]] || cp "$DOTSU_DIR/user/.config/bash/.bash_profile.example" "$DOTSU_DIR/user/.config/bash/.bash_profile"
[[ -f "$DOTSU_DIR/user/.config/bash/.bashrc" ]] || cp "$DOTSU_DIR/user/.config/bash/.bashrc.example" "$DOTSU_DIR/user/.config/bash/.bashrc"
[[ -f "$DOTSU_DIR/user/.config/fnott/fnott.ini" ]] || cp "$DOTSU_DIR/user/.config/fnott/fnott.ini.example" "$DOTSU_DIR/user/.config/fnott/fnott.ini"
[[ -f "$DOTSU_DIR/user/.config/foot/foot.ini" ]] || cp "$DOTSU_DIR/user/.config/foot/foot.ini.example" "$DOTSU_DIR/user/.config/foot/foot.ini"
[[ -f "$DOTSU_DIR/user/.config/hypr/hyprland.lua" ]] || cp "$DOTSU_DIR/user/.config/hypr/hyprland.lua.example" "$DOTSU_DIR/user/.config/hypr/hyprland.lua"
[[ -f "$DOTSU_DIR/user/.config/hypr/hyprpaper.conf" ]] || cp "$DOTSU_DIR/user/.config/hypr/hyprpaper.conf.example" "$DOTSU_DIR/user/.config/hypr/hyprpaper.conf"

# IO: Link user configuration overrides
ln -sf "$DOTSU_DIR/user/.config/bash/.bash_profile" "$HOME/.config/bash/user/.bash_profile"
ln -sf "$DOTSU_DIR/user/.config/bash/.bashrc" "$HOME/.config/bash/user/.bashrc"
ln -sf "$DOTSU_DIR/user/.config/fnott/fnott.ini" "$HOME/.config/fnott/user/fnott.ini"
ln -sf "$DOTSU_DIR/user/.config/foot/foot.ini" "$HOME/.config/foot/user/foot.ini"
ln -sf "$DOTSU_DIR/user/.config/hypr/hyprland.lua" "$HOME/.config/hypr/user/hyprland.lua"
ln -sf "$DOTSU_DIR/user/.config/hypr/hyprpaper.conf" "$HOME/.config/hypr/user/hyprpaper.conf"

# IO: Link user binaries
ln -sf "$DOTSU_DIR/user/.local/bin/"* "$HOME/.local/bin/"

# IO: Link personal wallpaper
ln -sf "$DOTSU_DIR/user/.config/wallpapers/wallpaper.jpg" "$HOME/.config/wallpapers/wallpaper.jpg"

# LOG: Print installation completion status
log_success "User environment configured successfully"

# UI: Dispatch optional setup components
dispatch "$DOTSU_DIR/user/setup" "Optional setup components" "Select components"
