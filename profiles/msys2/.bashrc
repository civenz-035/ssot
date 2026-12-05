# ============================================================
# 🚀 MSYS2 Profile for SSOT (Portable)
# ============================================================
# Location: ~/ssot/profiles/msys2/.bashrc
# Symlink: ~/.bashrc -> ~/ssot/profiles/msys2/.bashrc
# ============================================================

# Resolve SSOT location (works on any device)
if [[ -z "${SSOT:-}" ]]; then
    # Try to find SSOT from this file's location
    if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
        local _this_file="${BASH_SOURCE[0]}"
        # If symlink, resolve it
        if [[ -L "$_this_file" ]]; then
            local _resolved=$(readlink -f "$_this_file" 2>/dev/null || realpath "$_this_file" 2>/dev/null || echo "$_this_file")
            SSOT="$(cd "$(dirname "$_resolved")/../.." 2>/dev/null && pwd)"
        else
            SSOT="$(cd "$(dirname "$_this_file")/../.." 2>/dev/null && pwd)"
        fi
    else
        SSOT="$HOME/ssot"
    fi
    export SSOT
fi

# Device detection for MSYS2
export MY_DEVICE="${MY_DEVICE:-MSYS2}"
export JOE_ENV="${JOE_ENV:-MSYS2}"

# Load common profile (contains mode system, lazy load, banner)
[[ -f "$SSOT/profiles/_common/bashrc.sh" ]] && source "$SSOT/profiles/_common/bashrc.sh"

# MSYS2-specific shortcuts
alias ls='ls --color=auto'
alias ll='ls -la'
alias la='ls -A'
alias ..='cd ..'

# Windows home shortcut
if command -v cygpath >/dev/null 2>&1; then
    export WIN_HOME="$(cygpath -w "$HOME")"
fi
