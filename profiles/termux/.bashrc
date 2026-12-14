# ============================================================
# ~/.bashrc — SSOT Device Profile: TERMUX (termux)
# ============================================================
# Common startup logic lives in: profiles/_common/bashrc.sh
# Add machine/device-specific Bash overrides below if needed.
# ============================================================
export JOE_ENV="${JOE_ENV:-TERMUX}"
export MY_DEVICE="${MY_DEVICE:-termux}"
export SSOT="${SSOT:-$HOME/projects/ssot}"

[[ -f "$SSOT/profiles/_common/bashrc.sh" ]] && source "$SSOT/profiles/_common/bashrc.sh"

# opencode
export PATH=/data/data/com.termux/files/home/.opencode/bin:$PATH

# Added by simulator install script
[[ -f '/data/data/com.termux/files/home/simulator/lib/alias.sh' ]] && source '/data/data/com.termux/files/home/simulator/lib/alias.sh'
