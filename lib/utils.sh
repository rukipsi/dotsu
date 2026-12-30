#!/usr/bin/env bash

# SETUP: Resolve repository root directory
[[ -v DOTSU_DIR ]] || readonly DOTSU_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# LOG: Emit color-coded status messages
log_info() { printf "\e[34m[INFO]\e[0m %s\n" "$*"; }
log_success() { printf "\e[32m[SUCCESS]\e[0m %s\n" "$*"; }
log_warn() { printf "\e[33m[WARN]\e[0m %s\n" "$*" >&2; }
log_error() { printf "\e[31m[ERROR]\e[0m %s\n" "$*" >&2; }

# LOGIC: Prevent execution as the root user
deny_root() {
	if [[ $EUID -eq 0 ]]; then
		log_error "Do not run this script as root"
		exit 1
	fi
}

# UI: Prompt and capture user input
prompt_text() {
	printf "\e[35m[INPUT]\e[0m %s: " "$2"
	read -r "$1"
}
prompt_secret() {
	printf "\e[35m[INPUT]\e[0m %s (hidden): " "$2"
	read -rs "$1"
	printf "\n"
}

prompt_confirm() {
	local prompt_text="$1" default="${2:-y}" timeout="${3:-}" reply hint="[Y/n]"
	local -a opts=()
	[[ -n "$timeout" ]] && opts+=(-t "$timeout")
	[[ "$default" =~ ^[Nn]$ ]] && hint="[y/N]"

	printf "\e[35m[INPUT]\e[0m %s %s: " "$prompt_text" "$hint"
	read "${opts[@]}" -r reply || reply="$default"
	reply="${reply:-$default}"
	[[ "$reply" =~ ^[Yy]$ ]]
}

prompt_select() {
	local count="$1" label="$2" callback="$3" default="${4:-q}"
	local selection item i
	declare -A picked=()

	prompt_text selection "$label (e.g. 1 2, 'a' for all, 'q' to quit) [$default]"

	case "${selection:-$default}" in
	[Qq])
		log_info "Operation canceled"
		;;
	[Aa] | "all")
		for ((i = 1; i <= count; i++)); do
			"$callback" "$i"
		done
		;;
	*)
		for item in ${selection//,/ }; do
			if [[ "$item" =~ ^[0-9]+$ ]] && ((item >= 1 && item <= count)); then
				[[ -v picked["$item"] ]] && continue
				picked["$item"]=1
				"$callback" "$item"
			else
				log_warn "Ignoring invalid selection: $item"
			fi
		done
		;;
	esac
}

# UI: Render interactive menu and dispatch module installers
dispatch() {
	local target_dir="$1"
	local title="$2"
	local prompt_label="$3"
	local -a items=() scripts=() grid_items=()
	local entry col=0 idx=1 item

	for entry in "$target_dir"/*/install.sh; do
		[[ -f "$entry" ]] || continue
		items+=("$(basename "$(dirname "$entry")")")
		scripts+=("$entry")
	done

	if [[ ${#items[@]} -eq 0 ]]; then
		log_warn "No installers found in $target_dir"
		return 0
	fi

	for item in "${items[@]}"; do
		grid_items+=("$idx) $item")
		idx=$((idx + 1))
	done
	grid_items+=("a) all" "q) quit / skip")

	printf "\n"
	log_info "$title:"
	for item in "${grid_items[@]}"; do
		if ((col % 3 == 0)); then printf "       "; fi
		printf "%-18s" "$item"
		col=$((col + 1))
		if ((col % 3 == 0)); then printf "\n"; fi
	done
	if ((col % 3 != 0)); then printf "\n"; fi

	run_script() {
		local item_idx="$1"
		local script="${scripts[$((item_idx - 1))]}"
		printf "\n"
		log_info "Executing ${script#"$DOTSU_DIR/"}..."
		bash "$script"
	}

	prompt_select "${#scripts[@]}" "$prompt_label" run_script
	unset -f run_script
}

# UI: Render progress for background tasks
await() {
	local msg="$1"
	while [[ "$msg" == *. ]]; do msg="${msg%.}"; done
	shift

	[[ "${1:-}" != "sudo" ]] || sudo -v

	local log pid="" rc=0 dots="" old_trap
	log="$(mktemp)" || return 1
	old_trap="$(trap -p INT TERM)"
	trap '[[ -z "$pid" ]] || kill -TERM "$pid" 2>/dev/null || true; printf "\r\e[K\e[31m[ERROR]\e[0m %s canceled\e[?25h" "$msg" >&2; rm -f "$log"; trap - INT TERM; eval "$old_trap"; kill -s INT $$' INT TERM

	[[ -t 1 ]] || log_info "$msg..."

	"$@" >"$log" 2>&1 &
	pid=$!

	if [[ -t 1 ]]; then
		local tick=0
		printf '\e[?25l'
		while kill -0 "$pid" 2>/dev/null; do
			if ((tick % 7 == 0)); then
				printf "\r\e[K\e[34m[INFO]\e[0m %s%s" "$msg" "$dots"
				if [[ ${#dots} -ge 3 ]]; then dots=""; else dots+="."; fi
			fi
			tick=$((tick + 1))
			sleep 0.1
		done
		printf "\r\e[K\e[?25h"
	fi

	wait "$pid" 2>/dev/null || rc=$?
	trap - INT TERM
	eval "$old_trap"

	if [[ "$rc" -eq 0 ]]; then
		[[ ! -t 1 ]] || log_info "$msg..."
	else
		log_error "$msg failed"
		cat "$log" >&2
	fi

	rm -f "$log"
	return "$rc"
}
