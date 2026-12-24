#!/usr/bin/env bash
set -euo pipefail

# SETUP: Import shared utilities
source "$(dirname "${BASH_SOURCE[0]}")/../../../lib/utils.sh"

# LOGIC: Prevent execution as the root user
deny_root

# IO: Link WirePlumber configuration override
mkdir -p "$HOME/.config/wireplumber/wireplumber.conf.d"
ln -sf "$DOTSU_DIR/user/setup/wireplumber/config/10-disable-headset-autoswitch.conf" "$HOME/.config/wireplumber/wireplumber.conf.d/10-disable-headset-autoswitch.conf"

# SETUP: Restart WirePlumber service if active
systemctl --user try-restart wireplumber 2>/dev/null || true

# LOG: Print completion status
log_success "WirePlumber configured successfully"
