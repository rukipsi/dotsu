#!/usr/bin/env bash
set -euo pipefail

# SETUP: Import shared utilities
source "$(dirname "${BASH_SOURCE[0]}")/../../../lib/utils.sh"

# LOGIC: Prevent execution as the root user
deny_root

# IO: Install required dependencies
await "Installing rsync dependency" sudo pacman -S --needed --noconfirm rsync

# UI: Prompt and label backup partition
if prompt_confirm "Label a partition 'BACKUP' now?" "n"; then
	printf "\n"
	lsblk -o NAME,LABEL,SIZE,FSTYPE,MOUNTPOINTS
	printf "\n"

	prompt_text target_dev "Enter partition path to label (e.g. /dev/sda1)"

	if [[ -n "$target_dev" && -b "$target_dev" ]]; then
		sudo e2label "$target_dev" BACKUP
		log_success "Partition labeled successfully"
	else
		log_warn "Invalid or missing block device, skipping partition labeling"
	fi
fi

# IO: Link executable and system configurations
sudo ln -sf "$DOTSU_DIR/user/setup/backup/bin/backup" "/usr/local/bin/backup"
sudo ln -sf "$DOTSU_DIR/user/setup/backup/config/backup.service" "/etc/systemd/system/backup.service"
sudo ln -sf "$DOTSU_DIR/user/setup/backup/config/99-backup.rules" "/etc/udev/rules.d/99-backup.rules"

# SETUP: Reload systemd and udev daemon rules
sudo systemctl daemon-reload
sudo udevadm control --reload-rules

# LOG: Print completion status
log_success "Automated backup configured successfully"
