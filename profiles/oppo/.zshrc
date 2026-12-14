# ============================================================
# ~/.zshrc — SSOT Device Profile: OPPO (oppo)
# ============================================================
# Common startup logic lives in: profiles/_common/zshrc.zsh
# Add machine/device-specific Zsh overrides below if needed.
# ============================================================
export JOE_ENV="${JOE_ENV:-OPPO}"
export MY_DEVICE="${MY_DEVICE:-oppo}"
export SSOT="${SSOT:-$HOME/projects/ssot}"

[[ -f "$SSOT/profiles/_common/zshrc.zsh" ]] && source "$SSOT/profiles/_common/zshrc.zsh"
