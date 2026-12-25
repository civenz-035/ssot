# ============================================================
# ~/.bashrc — SSOT Device Profile: WSL (wsl)
# ============================================================
# Common startup logic lives in: profiles/_common/bashrc.sh
# Add machine/device-specific Bash overrides below if needed.
# ============================================================
export JOE_ENV="${JOE_ENV:-WSL}"
export MY_DEVICE="${MY_DEVICE:-wsl}"
export SSOT="${SSOT:-$HOME/projects/ssot}"

[[ -f "$SSOT/profiles/_common/bashrc.sh" ]] && source "$SSOT/profiles/_common/bashrc.sh"
if [ -f "/google/devshell/bashrc.google" ]; then
  source "/google/devshell/bashrc.google"
fi

# Hermes Agent command
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac

# maths-helper (mth, slv, calc, solve)
[ -f "/home/ubuntu/projects/maths-helper/maths.sh" ] && source "/home/ubuntu/projects/maths-helper/maths.sh"

# ML AI Code CLI
export PATH="/home/ubuntu/.mlai/bin:$PATH"
