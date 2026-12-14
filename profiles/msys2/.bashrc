# ============================================================
# ~/.bashrc — SSOT Device Profile: MSYS2 (msys2)
# ============================================================
# Common startup logic lives in: profiles/_common/bashrc.sh
# Add machine/device-specific Bash overrides below if needed.
# ============================================================
export JOE_ENV="MSYS2"
export MY_DEVICE="msys2"
export SSOT="${SSOT:-$HOME/projects/ssot}"
export SSOT_NO_BANNER=1

[[ -f "$SSOT/profiles/_common/bashrc.sh" ]] && source "$SSOT/profiles/_common/bashrc.sh"

# MSYS2-specific shortcuts
alias ls='ls --color=auto'
alias ll='ls -la'
alias la='ls -A'
alias ..='cd ..'
