# ============================================================
# ~/.zshrc — SSOT Device Profile: WSL2 (wsl2)
# ============================================================
# Common startup logic lives in: profiles/_common/zshrc.zsh
# Add machine/device-specific Zsh overrides below if needed.
# ============================================================
export JOE_ENV="${JOE_ENV:-WSL2}"
export MY_DEVICE="${MY_DEVICE:-wsl2}"
export SSOT="${SSOT:-$HOME/projects/ssot}"

[[ -f "$SSOT/profiles/_common/zshrc.zsh" ]] && source "$SSOT/profiles/_common/zshrc.zsh"
