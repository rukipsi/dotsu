#!/usr/bin/env bash
set -euo pipefail

# SETUP: Import shared utilities
source "$(dirname "${BASH_SOURCE[0]}")/../lib/utils.sh"

# LOGIC: Prevent execution as the root user
deny_root

# SETUP: Authenticate sudo upfront
sudo -v

# LOGIC: Verify active internet connection
if ! ping -c 1 -W 3 archlinux.org &>/dev/null; then
	log_error "No internet connection detected"
	exit 1
fi

# IO: Update system packages
await "Updating system packages" sudo pacman -Syu --needed --noconfirm base-devel

# IO: Bootstrap paru AUR helper
if ! command -v paru &>/dev/null; then
	await "Installing paru (AUR helper)" bash -c '
		tmp_dir="$(mktemp -d)"
		trap '\''rm -rf -- "$tmp_dir"'\'' EXIT
		git clone https://aur.archlinux.org/paru-bin.git "$tmp_dir/paru-bin" &&
		cd "$tmp_dir/paru-bin" &&
		makepkg -si --noconfirm
	'
fi

# IO: Install pacman packages
mapfile -t root_pkgs < <(grep -vE '^\s*#|^\s*$' "$DOTSU_DIR/root/packages/pacman.txt")
((${#root_pkgs[@]} == 0)) || await "Installing root pacman packages" sudo pacman -S --needed --noconfirm "${root_pkgs[@]}"

# IO: Install AUR packages
mapfile -t aur_root_pkgs < <(grep -vE '^\s*#|^\s*$' "$DOTSU_DIR/root/packages/aur.txt")
((${#aur_root_pkgs[@]} == 0)) || await "Installing root AUR packages" paru -S --needed --noconfirm "${aur_root_pkgs[@]}"

# IO: Download root assets from latest GitHub release
if [[ ! -d "$DOTSU_DIR/root/.local/share/icons/Bibata-Modern-Ice-Hypr" ]]; then
	await "Downloading root assets" bash -c "curl -sSfL 'https://github.com/rukipsi/dotsu/releases/latest/download/root.tar.gz' | tar -xzC '$DOTSU_DIR/root'"
fi

# IO: Prepare target directories
mkdir -p "$HOME/.config"/{bash/user,fnott/user,fontconfig,foot/user,hypr/user,yazi} "$HOME/.local/share/icons"

# IO: Create empty placeholders to prevent import errors
touch "$HOME/.config/bash/user/.bash_profile"
touch "$HOME/.config/bash/user/.bashrc"
touch "$HOME/.config/fnott/user/fnott.ini"
touch "$HOME/.config/foot/user/foot.ini"
touch "$HOME/.config/hypr/user/hyprland.lua"
touch "$HOME/.config/hypr/user/hyprpaper.conf"

# IO: Link core configuration files
ln -sf "$DOTSU_DIR/root/.config/bash/.bash_profile" "$HOME/.config/bash/.bash_profile"
ln -sf "$DOTSU_DIR/root/.config/bash/.bashrc" "$HOME/.config/bash/.bashrc"
ln -sf "$DOTSU_DIR/root/.config/fnott/fnott.ini" "$HOME/.config/fnott/fnott.ini"
ln -sf "$DOTSU_DIR/root/.config/fontconfig/fonts.conf" "$HOME/.config/fontconfig/fonts.conf"
ln -sf "$DOTSU_DIR/root/.config/foot/foot.ini" "$HOME/.config/foot/foot.ini"
ln -sf "$DOTSU_DIR/root/.config/hypr/hyprland.lua" "$HOME/.config/hypr/hyprland.lua"
ln -sf "$DOTSU_DIR/root/.config/hypr/hyprpaper.conf" "$HOME/.config/hypr/hyprpaper.conf"
ln -sf "$DOTSU_DIR/root/.config/hypr/hyprtoolkit.conf" "$HOME/.config/hypr/hyprtoolkit.conf"
ln -sf "$DOTSU_DIR/root/.config/yazi/"*.toml "$HOME/.config/yazi/"

# IO: Link root asset directories
ln -sfn "$DOTSU_DIR/root/.local/share/icons/Bibata-Modern-Ice" "$HOME/.local/share/icons/Bibata-Modern-Ice"
ln -sfn "$DOTSU_DIR/root/.local/share/icons/Bibata-Modern-Ice-Hypr" "$HOME/.local/share/icons/Bibata-Modern-Ice-Hypr"

# SETUP: Configure global hook for interactive non-login shells
if ! grep -q 'config/bash' /etc/bash.bashrc 2>/dev/null; then
	printf '\n[ -f "$HOME/.config/bash/.bashrc" ] && . "$HOME/.config/bash/.bashrc"\n' | sudo tee -a /etc/bash.bashrc >/dev/null
fi

# SETUP: Configure global hook for login shells
printf '[ -n "${BASH_VERSION:-}" ] && [ -f "$HOME/.config/bash/.bash_profile" ] && . "$HOME/.config/bash/.bash_profile"\n' | sudo tee /etc/profile.d/xdg_bash.sh >/dev/null

# WRAP: Remove default skeleton bash files
rm -f "$HOME"/.bash_{history,logout,profile} "$HOME/.bashrc"

# SETUP: Enable network services
await "Enabling network services" sudo systemctl enable --now iwd

# LOG: Print completion status
log_warn "Please reboot your system to apply all changes"
log_success "Root environment configured successfully"

# UI: Prompt to configure user environment
printf "\n"
if prompt_confirm "Configure user environment now?" "y"; then
	bash "$DOTSU_DIR/user/install.sh"
fi
