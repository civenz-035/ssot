#!/bin/bash
# ============================================================
# 🎨 SSOT Universal Cute Banner
# ============================================================
# Works on: MSYS2, Git Bash, WSL, Termux, macOS, Linux
# Usage: source "$SSOT/core/banner.sh" && ssot_welcome
# ============================================================

# Check if colors supported
_ssot_supports_color() {
    if [[ -n "${NO_COLOR:-}" ]] || [[ ! -t 1 ]]; then
        return 1
    fi
    return 0
}

# Initialize colors
_ssot_init_colors() {
    if _ssot_supports_color; then
        SSOT_RED='\033[0;31m'
        SSOT_GREEN='\033[0;32m'
        SSOT_YELLOW='\033[1;33m'
        SSOT_BLUE='\033[0;34m'
        SSOT_PURPLE='\033[0;35m'
        SSOT_CYAN='\033[0;36m'
        SSOT_WHITE='\033[1;37m'
        SSOT_DIM='\033[2m'
        SSOT_RESET='\033[0m'
        SSOT_BOLD='\033[1m'
    else
        SSOT_RED=''
        SSOT_GREEN=''
        SSOT_YELLOW=''
        SSOT_BLUE=''
        SSOT_PURPLE=''
        SSOT_CYAN=''
        SSOT_WHITE=''
        SSOT_DIM=''
        SSOT_RESET=''
        SSOT_BOLD=''
    fi
}

# Mode icons (emoji)
SSOT_ICON_MINIMAL="🚀"
SSOT_ICON_STANDARD="⚡"
SSOT_ICON_FULL="🌟"
SSOT_ICON_DEV="💻"
SSOT_ICON_SERVER="🖥️"

# Get mode info
_ssot_get_mode_info() {
    local mode="${SSOT_MODE:-standard}"
    local env="${JOE_ENV:-$MY_DEVICE}"
    
    case "$mode" in
        minimal|min)
            echo "${SSOT_ICON_MINIMAL}|${SSOT_CYAN}|MINI|0.3s"
            ;;
        standard|std)
            echo "${SSOT_ICON_STANDARD}|${SSOT_GREEN}|STD|0.3s"
            ;;
        full)
            echo "${SSOT_ICON_FULL}|${SSOT_PURPLE}|FULL|2-3s"
            ;;
        *)
            echo "${SSOT_ICON_STANDARD}|${SSOT_GREEN}|STD|0.3s"
            ;;
    esac
}

# Determine device emoji
_ssot_get_device_icon() {
    local env="${JOE_ENV:-${MY_DEVICE:-unknown}}"
    case "$env" in
        *MSYS2*|*MINGW*) echo "🪟" ;;
        *WSL*) echo "🐧" ;;
        *TERMUX*) echo "📱" ;;
        *MUMU*|*OPPO*|*ACODEX*) echo "📱" ;;
        Darwin|*mac*) echo "🍎" ;;
        Linux*) echo "🐧" ;;
        *) echo "💻" ;;
    esac
}

# Draw main banner
ssot_banner() {
    _ssot_init_colors

    local icon color short speed device
    case "${SSOT_MODE:-standard}" in
        minimal|min) icon="$SSOT_ICON_MINIMAL"; color="$SSOT_CYAN";   short="MINI"; speed="0.3s" ;;
        full)        icon="$SSOT_ICON_FULL";    color="$SSOT_PURPLE"; short="FULL"; speed="2-3s" ;;
        *)           icon="$SSOT_ICON_STANDARD"; color="$SSOT_GREEN";  short="STD";  speed="0.3s" ;;
    esac
    case "${JOE_ENV:-${MY_DEVICE:-unknown}}" in
        *MSYS2*|*MINGW*)      device="🪟" ;;
        *WSL*|Linux*)         device="🐧" ;;
        *TERMUX*|*MUMU*|*OPPO*|*ACODEX*) device="📱" ;;
        Darwin|*mac*)         device="🍎" ;;
        *)                    device="💻" ;;
    esac

    echo ""
    echo -e "${color}    ╭──────────────────────────────╮${SSOT_RESET}"
    echo -e "${color}    │ ${SSOT_WHITE}${device}${icon}  Cupid SSOT ${short}${color}  │${SSOT_RESET}"
    echo -e "${color}    │ ${SSOT_DIM}Startup: ${speed} | ${JOE_ENV:-Local}${color}   │${SSOT_RESET}"
    echo -e "${color}    ╰──────────────────────────────╯${SSOT_RESET}"
}

# Draw status box
ssot_status_box() {
    _ssot_init_colors
    
    local mode="${SSOT_MODE:-standard}"
    local blesh="${SSOT_NO_BLESH:-1}"
    local completion="${SSOT_BASH_COMPLETION:-0}"
    local lazy="${SSOT_LAZY_MODULES:-1}"
    
    # Status symbols
    local blesh_symbol="❌"
    local comp_symbol="❌"
    local lazy_symbol="⏳"
    
    [[ "$blesh" == "0" ]] && blesh_symbol="✅"
    [[ "$completion" == "1" ]] && comp_symbol="✅"
    [[ "$lazy" == "1" ]] && lazy_symbol="⚡"
    
    echo ""
    echo -e "${SSOT_DIM}┌─ Current Status ───────────────────┐${SSOT_RESET}"
    echo -e "${SSOT_DIM}│${SSOT_RESET}  Mode:      ${SSOT_BOLD}${mode}${SSOT_RESET}"
    echo -e "${SSOT_DIM}│${SSOT_RESET}  BLE.sh:    ${blesh_symbol}  ${SSOT_DIM}(run: blesh)${SSOT_RESET}"
    echo -e "${SSOT_DIM}│${SSOT_RESET}  Tab Comp:  ${comp_symbol}  ${SSOT_DIM}(Tab = complete)${SSOT_RESET}"
    echo -e "${SSOT_DIM}│${SSOT_RESET}  Modules:   ${lazy_symbol}  ${SSOT_DIM}(lazy loaded)${SSOT_RESET}"
    echo -e "${SSOT_DIM}└────────────────────────────────────┘${SSOT_RESET}"
}

# Draw quick menu
ssot_quick_menu() {
    _ssot_init_colors
    
    echo ""
    echo -e "${SSOT_CYAN}╭── Quick Mode Switch ───────────────╮${SSOT_RESET}"
    echo -e "${SSOT_CYAN}│${SSOT_RESET}  ${SSOT_ICON_MINIMAL}  ${SSOT_BOLD}min${SSOT_RESET}    Fastest (basic only)"
    echo -e "${SSOT_CYAN}│${SSOT_RESET}  ${SSOT_ICON_STANDARD}  ${SSOT_BOLD}std${SSOT_RESET}    Balanced + Tab comp"
    echo -e "${SSOT_CYAN}│${SSOT_RESET}  ${SSOT_ICON_FULL}  ${SSOT_BOLD}full${SSOT_RESET}   All features + autocomplete"
    echo -e "${SSOT_CYAN}│${SSOT_RESET}                                    "
    echo -e "${SSOT_CYAN}│${SSOT_RESET}  ${SSOT_YELLOW}💡${SSOT_RESET}  ${SSOT_DIM}blesh = fancy autocomplete${SSOT_RESET}"
    echo -e "${SSOT_CYAN}│${SSOT_RESET}  ${SSOT_YELLOW}💡${SSOT_RESET}  ${SSOT_DIM}ssot-help = all commands${SSOT_RESET}"
    echo -e "${SSOT_CYAN}╰────────────────────────────────────╯${SSOT_RESET}"
}

# Full welcome screen
ssot_welcome() {
    ssot_banner
    ssot_status_box
    ssot_quick_menu
    echo ""
}

# Compact one-liner status
ssot_mini_status() {
    _ssot_init_colors
    local mode="${SSOT_MODE:-std}"
    local blesh=""
    [[ "${SSOT_NO_BLESH:-1}" == "0" ]] && blesh="+ble"
    echo -e "${SSOT_DIM}[${mode:0:3}${blesh}]${SSOT_RESET}"
}

# Mode switchers (reboot shell)
ssot_min() {
    _ssot_init_colors
    echo -e "${SSOT_CYAN}Switching to MINIMAL mode...${SSOT_RESET}"
    export SSOT_MODE=minimal
    exec bash --login
}

ssot_std() {
    _ssot_init_colors
    echo -e "${SSOT_GREEN}Switching to STANDARD mode...${SSOT_RESET}"
    export SSOT_MODE=standard
    exec bash --login
}

ssot_full() {
    _ssot_init_colors
    echo -e "${SSOT_PURPLE}Switching to FULL mode...${SSOT_RESET}"
    export SSOT_MODE=full
    export SSOT_NO_BLESH=0
    exec bash --login
}

# Prevent double-loading
if [[ -n "${_SSOT_BANNER_LOADED:-}" ]]; then
    return 0
fi
_SSOT_BANNER_LOADED=1

# Short aliases (only if not already defined)
if ! type min >/dev/null 2>&1; then
    alias min='ssot_min'
    alias std='ssot_std'
    alias full='ssot_full'
fi

# Note: Auto-show is now handled by _common/bashrc.sh to prevent double-loading
# Use: source "$SSOT/core/banner.sh" && ssot_welcome  (to show manually)
