# SETUP: Restrict execution to interactive sessions
[[ $- != *i* ]] && return

# SETUP: Configure shell history preservation
export HISTCONTROL=ignoreboth:erasedups
export HISTFILE="$HOME/.local/state/bash/history"

# IO: Create history directory structure
[[ -d "${HISTFILE%/*}" ]] || mkdir -p "${HISTFILE%/*}" 2>/dev/null

# SETUP: Export customized sudo password prompt
export SUDO_PROMPT=$'\e[31m[SUDO]\e[0m Enter password for %u: '

# SETUP: Define colorized utility aliases
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ls='ls --color=auto -hF'

# SETUP: Define prompt color palette
C_RESET='\[\e[0m\]'
C_USER_BG='\[\e[48;2;27;83;62m\]'
C_USER_FG='\[\e[32m\]'
C_DIR_BG='\[\e[48;2;44;71;118m\]'
C_DIR_FG='\[\e[34m\]'
C_GIT_BG='\[\e[48;2;67;63;120m\]'
C_GIT_FG='\[\e[35m\]'
C_ERR_BG='\[\e[48;2;111;48;61m\]'
C_ERR_FG='\[\e[31m\]'
C_DIV_FG='\[\e[38;2;155;159;163m\]'
C_SYMBOL='\[\e[37m\]'

# LOGIC: Resolve distribution icon
get_distro_icon() {
	local id="" key val
	if [[ -r /etc/os-release ]]; then
		while IFS='=' read -r key val; do
			if [[ "$key" == "ID" ]]; then
				id="${val//\"/}"
				break
			fi
		done </etc/os-release
	fi
	case "${id,,}" in
	arch) echo "" ;;
	ubuntu) echo "" ;;
	debian) echo "" ;;
	fedora) echo "" ;;
	manjaro) echo "" ;;
	nixos) echo "" ;;
	gentoo) echo "" ;;
	opensuse* | suse) echo "" ;;
	alpine) echo "" ;;
	void) echo "" ;;
	pop) echo "" ;;
	kali) echo "" ;;
	*) echo "" ;;
	esac
}

# SETUP: Define prompt iconography
ICON_USER=$(get_distro_icon)
unset -f get_distro_icon
ICON_DIR=""
ICON_GIT=""
ICON_ERR="󰅚"

# LOGIC: Resolve current Git branch without spawning subprocesses
get_git_branch() {
	REPLY=""
	local dir="${PWD%/}" head_file="" head="" gitdir=""
	while :; do
		if [[ -f "$dir/.git/HEAD" ]]; then
			head_file="$dir/.git/HEAD"
			break
		elif [[ -f "$dir/.git" ]]; then
			IFS= read -r gitdir <"$dir/.git" 2>/dev/null || break
			if [[ "$gitdir" == "gitdir: "* ]]; then
				gitdir="${gitdir#gitdir: }"
				[[ "$gitdir" == /* ]] || gitdir="${dir:-/}/$gitdir"
				[[ -f "$gitdir/HEAD" ]] && head_file="$gitdir/HEAD"
			fi
			break
		fi
		[[ -z "$dir" ]] && break
		dir="${dir%/*}"
	done

	[[ -n "$head_file" ]] || return 0
	IFS= read -r head <"$head_file" 2>/dev/null || return 0
	[[ "$head" == "ref: refs/heads/"* ]] && REPLY="${head#ref: refs/heads/}"
}

# UI: Render dynamic shell prompt
set_prompt() {
	local exit_code=$?
	local REPLY=""

	# UI: Append user identity badge
	PS1="${C_USER_BG}${C_USER_FG} ${ICON_USER} \u@\h ${C_RESET}"
	PS1+="${C_DIV_FG} – ${C_RESET}"

	# UI: Append working directory badge
	PS1+="${C_DIR_BG}${C_DIR_FG} ${ICON_DIR} \w ${C_RESET}"

	# UI: Append git branch badge when inside repository
	get_git_branch
	if [[ -n "$REPLY" ]]; then
		PS1+="${C_DIV_FG} – ${C_RESET}"
		PS1+="${C_GIT_BG}${C_GIT_FG} ${ICON_GIT} ${REPLY} ${C_RESET}"
	fi

	# UI: Append error exit status badge on command failure
	if ((exit_code != 0)); then
		PS1+="${C_DIV_FG} – ${C_RESET}"
		PS1+="${C_ERR_BG}${C_ERR_FG} ${ICON_ERR} ${exit_code} ${C_RESET}"
	fi

	# UI: Append terminal prompt symbol
	PS1+=" ${C_SYMBOL}\$${C_RESET} "
}

# SETUP: Register prompt rendering command
PROMPT_COMMAND=set_prompt

# SETUP: Import user configuration
[[ -f "$HOME/.config/bash/user/.bashrc" ]] && source "$HOME/.config/bash/user/.bashrc"
