# ============================================================
# ~/.zshrc — SSOT Device Profile: linux (linux)
# ============================================================
# Common startup logic lives in: profiles/_common/zshrc.zsh
# Add machine/device-specific Zsh overrides below if needed.
# ============================================================
export JOE_ENV="${JOE_ENV:-LINUX}"
export MY_DEVICE="${MY_DEVICE:-linux}"
export SSOT="${SSOT:-$HOME/projects/ssot}"

[[ -f "$SSOT/profiles/_common/zshrc.zsh" ]] && source "$SSOT/profiles/_common/zshrc.zsh"

# maths-helper (mth, slv, calc, solve)
[ -f "/home/ubuntu/projects/maths-helper/maths.sh" ] && source "/home/ubuntu/projects/maths-helper/maths.sh"

# ML AI Code CLI
export PATH="/home/ubuntu/.mlai/bin:$PATH"
