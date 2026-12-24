#!/usr/bin/env bash
set -euo pipefail

# SETUP: Import shared utilities
source "$(dirname "${BASH_SOURCE[0]}")/../../../lib/utils.sh"

# LOGIC: Prevent execution as the root user
deny_root

# IO: Install required dependencies
await "Installing zram-generator dependency" sudo pacman -S --needed --noconfirm zram-generator

# IO: Install zram generator configuration
sudo install -m 644 "$DOTSU_DIR/user/setup/zram/config/zram-generator.conf" "/etc/systemd/zram-generator.conf"

# SETUP: Reload and restart zram generator service
sudo systemctl daemon-reload
sudo systemctl restart systemd-zram-setup@zram0.service

# LOG: Print completion status
log_success "ZRAM configured successfully"
