#!/usr/bin/env bash
set -euo pipefail

# SETUP: Import shared utilities
source "$(dirname "${BASH_SOURCE[0]}")/../../../lib/utils.sh"

# LOGIC: Prevent execution as the root user
deny_root

# UI: Optionally provision remote exit-node server via SSH
if prompt_confirm "Provision a remote exit-node server via SSH?" "n"; then
	log_info "Server setup (Oracle Cloud Free Tier / VPS):"
	printf "       1. Create an OCI account:\n"
	printf "          - Sign up at https://www.oracle.com/cloud/free/ and set your Home Region (e.g. Japan East (Tokyo) — cannot be changed later)\n"
	printf "          - Wait for the activation email and sign in at https://cloud.oracle.com/\n"
	printf "\n"
	printf "       2. Create a VCN (Network):\n"
	printf "          - Top-left menu -> Networking -> Virtual cloud networks -> Actions -> Start VCN Wizard\n"
	printf "          - Select 'Create VCN with Internet Connectivity' and click 'Start VCN Wizard'\n"
	printf "          - Enter a VCN name (e.g. 'tokyo'), leave the rest at defaults (10.0.0.0/16, DNS hostnames ON, public 10.0.0.0/24, private 10.0.1.0/24)\n"
	printf "          - Click 'Next' -> 'Create' -> 'View VCN'\n"
	printf "\n"
	printf "       3. Open UDP port 41641 in the VCN firewall:\n"
	printf "          - Inside your VCN page, click the 'Security' tab\n"
	printf "          - Under 'Security Lists', click 'Default Security List for <vcn>' (NOT 'security list for private subnet-...')\n"
	printf "          - Click the 'Security rules' tab -> under 'Ingress Rules', click 'Add Ingress Rules'\n"
	printf "          - Stateless: OFF | Source Type: CIDR | Source CIDR: 0.0.0.0/0 | IP Protocol: UDP | Source Port Range: (blank) | Destination Port Range: 41641\n"
	printf "          - Click 'Add Ingress Rules'\n"
	printf "\n"
	printf "       4. Create the Ubuntu VM instance:\n"
	printf "          - Top-left menu -> Compute -> Instances -> 'Create instance'\n"
	printf "          - Step 1 (Basic information):\n"
	printf "            - Name: enter any name (e.g. 'tokyo')\n"
	printf "            - Image and shape -> 'Change image' -> select Canonical Ubuntu (24.04 or 26.04)\n"
	printf "            - Image and shape -> 'Change shape' -> select Always Free (VM.Standard.E2.1.Micro under AMD, or VM.Standard.A1.Flex under Ampere)\n"
	printf "          - Step 2 (Security): leave defaults -> click 'Next'\n"
	printf "          - Step 3 (Networking):\n"
	printf "            - Select 'Select existing subnet' -> Subnet: 'public subnet-<vcn> (regional)'\n"
	printf "            - Ensure 'Automatically assign public IPv4 address' is ON\n"
	printf "            - Add SSH keys -> 'Upload public key file (.pub)' or 'Paste public key' using ~/.ssh/id_ed25519.pub (recommended),\n"
	printf "              or choose 'Generate a key pair for me' and click 'Download private key'\n"
	printf "          - Step 4 (Storage) -> click 'Next' -> Review -> click 'Create'\n"
	printf "          - Wait until state is 'Running' and copy the Public IPv4 address\n"
	printf "\n"

	server_host=""
	ssh_key=""
	declare -a ssh_opts=()
	prompt_text server_host "Enter SSH target (e.g. ubuntu@<PUBLIC_IP>, empty to skip)"
	if [[ -n "$server_host" ]]; then
		command -v ssh &>/dev/null || await "Installing openssh dependency" sudo pacman -S --needed --noconfirm openssh
		prompt_text ssh_key "Enter SSH private key path (empty for default ~/.ssh key)"
		if [[ -n "$ssh_key" ]]; then
			ssh_key="${ssh_key/#\~/$HOME}"
			chmod 600 "$ssh_key" 2>/dev/null || true
			ssh_opts=(-i "$ssh_key")
		fi

		log_info "Deploying server.sh to $server_host..."
		remote_script="/tmp/dotsu-vpn-server.sh"
		ssh "${ssh_opts[@]}" "$server_host" "cat > '$remote_script'" <"$DOTSU_DIR/user/setup/vpn/scripts/server.sh"
		ssh -t "${ssh_opts[@]}" "$server_host" "bash '$remote_script'; rc=\$?; rm -f '$remote_script'; exit \$rc"
	else
		log_info "SSH into your VM (ssh [-i /path/to/key.key] ubuntu@<PUBLIC_IP>) and run:"
		printf "       curl -fsSL https://raw.githubusercontent.com/rukipsi/dotsu/main/user/setup/vpn/scripts/server.sh | bash\n"
	fi
	printf "\n"
fi

# IO: Install required dependencies
await "Installing tailscale dependency" sudo pacman -S --needed --noconfirm tailscale

# SETUP: Enable and start Tailscale daemon
await "Enabling Tailscale daemon" sudo systemctl enable --now tailscaled

# IO: Prepare target directories and link executables/configs
mkdir -p "$HOME/.local/bin" "$HOME/.config/hypr/user/setup"
ln -sf "$DOTSU_DIR/user/setup/vpn/bin/"* "$HOME/.local/bin/"
ln -sf "$DOTSU_DIR/user/setup/vpn/config/vpn.lua" "$HOME/.config/hypr/user/setup/vpn.lua"

# SETUP: Authenticate device using the same Tailscale account and grant operator permissions
if tailscale status --json 2>/dev/null | grep -Eq '"BackendState":[[:space:]]*"(NeedsLogin|NoState)"'; then
	log_info "Authenticate this client using the same Tailscale account as your server"
	sudo -v
	up_output=""
	while IFS= read -r line; do
		up_output+="$line"$'\n'
		if [[ "$line" =~ https?://[^[:space:]]+ ]]; then
			log_info "Authenticate this device: ${BASH_REMATCH[0]}"
		fi
	done < <(sudo tailscale up --operator="$USER" 2>&1)

	rc=0
	wait "$!" || rc=$?
	if [[ "$rc" -ne 0 ]]; then
		printf '%s' "$up_output" >&2
		exit "$rc"
	fi
else
	sudo tailscale set --operator="$USER"
fi

# LOG: Print usage and completion status
log_info "Autostart: enabled on Hyprland startup | Toggle: SUPER + SHIFT + V"
log_info "CLI: vpn [on | off | toggle | status]"
log_success "VPN configured successfully"
