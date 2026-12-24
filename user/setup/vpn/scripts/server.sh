#!/usr/bin/env bash
set -euo pipefail

# LOG: Emit standalone color-coded status messages
log_info() { printf "\e[34m[INFO]\e[0m %s\n" "$*"; }
log_success() { printf "\e[32m[SUCCESS]\e[0m %s\n" "$*"; }

# LOGIC: Verify sudo access
sudo -v

# SETUP: Allow direct WireGuard UDP traffic through host firewall before Tailscale creates dynamic chains
if command -v ufw &>/dev/null && sudo ufw status | grep -q "Status: active"; then
	sudo ufw allow 41641/udp
elif command -v iptables &>/dev/null; then
	sudo iptables -C INPUT -p udp --dport 41641 -j ACCEPT 2>/dev/null || sudo iptables -I INPUT 1 -p udp --dport 41641 -j ACCEPT
	if command -v ip6tables &>/dev/null; then
		sudo ip6tables -C INPUT -p udp --dport 41641 -j ACCEPT 2>/dev/null || sudo ip6tables -I INPUT 1 -p udp --dport 41641 -j ACCEPT
	fi
	if command -v netfilter-persistent &>/dev/null; then
		sudo netfilter-persistent save
	elif [[ -d /etc/iptables ]]; then
		sudo sh -c 'iptables-save > /etc/iptables/rules.v4'
		command -v ip6tables-save &>/dev/null && sudo sh -c 'ip6tables-save > /etc/iptables/rules.v6'
	fi
fi

# IO: Install Tailscale
curl -fsSL https://tailscale.com/install.sh | sh

# SETUP: Enable IP forwarding
printf 'net.ipv4.ip_forward = 1\nnet.ipv6.conf.all.forwarding = 1\n' | sudo tee /etc/sysctl.d/99-tailscale.conf >/dev/null
sudo sysctl -p /etc/sysctl.d/99-tailscale.conf

# SETUP: Advertise server as Tailscale exit node
state_json="$(tailscale status --json 2>/dev/null || true)"
if [[ -z "$state_json" ]] || grep -Eq '"BackendState":[[:space:]]*"(NeedsLogin|NoState|Stopped)"' <<<"$state_json"; then
	log_info "Follow the printed login link to authenticate this server to your Tailscale account"
	sudo tailscale up --advertise-exit-node
else
	sudo tailscale set --advertise-exit-node
fi

# LOG: Print remaining manual Tailscale console steps
node_name="$(uname -n)"
node_name="${node_name%%.*}"

printf "\n"
log_info "Next steps in Tailscale Admin Console (https://login.tailscale.com/admin/machines):"
printf "       1. Click '...' next to '%s' -> Edit route settings (Set up exit node):\n" "$node_name"
printf "          - Check 'Allow exit node routing for %s' -> Save\n" "$node_name"
printf "       2. Click '...' next to '%s' -> Disable key expiry\n" "$node_name"
if [[ "$node_name" != "tokyo" ]]; then
	printf "       3. Update NODE='%s' in user/setup/vpn/bin/vpn\n" "$node_name"
fi
log_success "Exit node server configured successfully"
