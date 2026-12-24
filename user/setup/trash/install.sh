#!/usr/bin/env bash
set -euo pipefail

# SETUP: Import shared utilities
source "$(dirname "${BASH_SOURCE[0]}")/../../../lib/utils.sh"

# LOGIC: Prevent execution as the root user
deny_root

# IO: Prepare trash and binary directories
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/Trash"/{files,info}

# IO: Link trash utility executable
ln -sf "$DOTSU_DIR/user/setup/trash/bin/"* "$HOME/.local/bin/"

# LOG: Print completion status
log_success "Trash utilities configured successfully"
