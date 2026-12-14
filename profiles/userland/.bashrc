# ============================================================
# ~/.bashrc — SSOT Device Profile: USERLAND (userland)
# ============================================================
# Common startup logic lives in: profiles/_common/bashrc.sh
# Add machine/device-specific Bash overrides below if needed.
# ============================================================
export JOE_ENV="${JOE_ENV:-USERLAND}"
export MY_DEVICE="${MY_DEVICE:-userland}"
export SSOT="${SSOT:-$HOME/projects/ssot}"

[[ -f "$SSOT/profiles/_common/bashrc.sh" ]] && source "$SSOT/profiles/_common/bashrc.sh"
[[ -f "/google/devshell/bashrc.google" ]] && source "/google/devshell/bashrc.google"
