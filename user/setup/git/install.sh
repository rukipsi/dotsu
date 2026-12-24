#!/usr/bin/env bash
set -euo pipefail

# SETUP: Import shared utilities
source "$(dirname "${BASH_SOURCE[0]}")/../../../lib/utils.sh"

# SETUP: Define configurable parameters
readonly GIT_EDITOR="nano"

# LOGIC: Prevent execution as the root user
deny_root

# IO: Install required dependencies
await "Installing git, nano, and openssh dependencies" sudo pacman -S --needed --noconfirm git nano openssh

# LOGIC: Resolve or prompt for Git user profile
git_name="$(git config --global user.name 2>/dev/null || true)"
git_email="$(git config --global user.email 2>/dev/null || true)"

prompt_profile() {
	git_name=""
	git_email=""
	while [[ -z "$git_name" ]]; do
		prompt_text git_name "Enter your Git username"
	done
	while [[ -z "$git_email" ]]; do
		prompt_text git_email "Enter your Git email address"
	done
}

if [[ -n "$git_name" && -n "$git_email" ]]; then
	log_info "Detected profile: $git_name <$git_email>"
	if ! prompt_confirm "Keep existing Git profile?"; then
		prompt_profile
	fi
else
	prompt_profile
fi
unset -f prompt_profile

# IO: Prepare target directories and migrate legacy config
mkdir -p "$HOME/.config/git/hooks"
[[ ! -f "$HOME/.gitconfig" || -e "$HOME/.config/git/config" ]] || mv "$HOME/.gitconfig" "$HOME/.config/git/config"
touch "$HOME/.config/git/config"
rm -f "$HOME/.gitconfig"

# SETUP: Configure global Git profile and hooks
git config --global user.name "$git_name"
git config --global user.email "$git_email"
git config --global core.hooksPath "$HOME/.config/git/hooks"
git config --global core.editor "$GIT_EDITOR"
git config --global gpg.format ssh
git config --global commit.gpgsign true

# IO: Link global Git ignore and commit hook
ln -sf "$DOTSU_DIR/user/setup/git/config/ignore" "$HOME/.config/git/ignore"
ln -sf "$DOTSU_DIR/user/setup/git/hooks/commit-msg" "$HOME/.config/git/hooks/commit-msg"

# LOGIC: Generate user SSH key pair if missing
key_path="$HOME/.ssh/id_ed25519"
if [[ ! -f "$key_path" || ! -f "$key_path.pub" ]]; then
	mkdir -p "$HOME/.ssh"
	chmod 700 "$HOME/.ssh"
	ssh-keygen -t ed25519 -C "$git_email" -f "$key_path"
fi

# SETUP: Configure Git commit signing key
git config --global user.signingkey "$key_path.pub"

# IO: Copy public key to clipboard if inside Wayland session
clipboard_note=""
if [[ -n "${WAYLAND_DISPLAY:-}" ]] && command -v wl-copy &>/dev/null && wl-copy <"$key_path.pub" 2>/dev/null; then
	clipboard_note=" (copied to clipboard)"
fi

# LOG: Print public key and configuration instructions
log_info "Public key$clipboard_note:"
printf "       %s\n" "$(<"$key_path.pub")"
log_info "Configure GitHub keys (Settings -> SSH and GPG keys -> New SSH key):"
printf "       1. Add once as an 'Authentication Key'\n"
printf "       2. Add again as a 'Signing Key'\n"

# LOG: Print completion status
log_success "Git and SSH configured successfully"
