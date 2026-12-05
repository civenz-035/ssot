#!/bin/bash
# ============================================================
# SSOT Cute Banner & Status Display for MSYS2
# ============================================================
# Part of: ~/ssot/profiles/msys2/
# ============================================================

# Color definitions (disable if NO_COLOR set)
if [[ -n "${NO_COLOR:-}" ]]; then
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
else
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
fi

# Mode icons
MODE_ICON_MINIMAL="🚀"
MODE_ICON_STANDARD="⚡"
MODE_ICON_FULL="🌟"

# Mode colors
MODE_COLOR_MINIMAL="$SSOT_CYAN"
MODE_COLOR_STANDARD="$SSOT_GREEN"
MODE_COLOR_FULL="$SSOT_PURPLE"

# Get current mode info
_ssot_get_mode_info() {
    local mode="${SSOT_MODE:-standard}"
    case "$mode" in
        minimal)
            echo "${MODE_ICON_MINIMAL}|${MODE_COLOR_MINIMAL}|MINI|0.3s|$SSOT_CYAN"
            ;;
        standard)
            echo "${MODE_ICON_STANDARD}|${MODE_COLOR_STANDARD}|STD|0.3s|$SSOT_GREEN"
            ;;
        full)
            echo "${MODE_ICON_FULL}|${MODE_COLOR_FULL}|FULL|2-3s|$SSOT_PURPLE"
            ;;
        *)
            echo "${MODE_ICON_STANDARD}|${MODE_COLOR_STANDARD}|STD|0.3s|$SSOT_GREEN"
            ;;
    esac
}

# Draw cute logo
ssot_banner() {
    local mode_info=$(_ssot_get_mode_info)
    local icon=$(echo "$mode_info" | cut -d'|' -f1)
    local color=$(echo "$mode_info" | cut -d'|' -f2)
    local short=$(echo "$mode_info" | cut -d'|' -f3)
    local speed=$(echo "$mode_info" | cut -d'|' -f4)
    
    echo ""
    echo -e "${color}    ╭──────────────────────────────╮${SSOT_RESET}"
    echo -e "${color}    │ ${SSOT_WHITE}${icon}  Cupid SSOT ${short} Mode${color}   │${SSOT_RESET}"
    echo -e "${color}    │ ${SSOT_DIM}Startup: ${speed}${color}                    │${SSOT_RESET}"
    echo -e "${color}    ╰──────────────────────────────╯${SSOT_RESET}"
}

# Draw status box
ssot_status_box() {
    local mode="${SSOT_MODE:-standard}"
    local blesh_status="${SSOT_NO_BLESH:-1}"
    local completion_status="${SSOT_BASH_COMPLETION:-0}"
    
    # Status symbols
    local blesh_symbol="❌"
    local comp_symbol="❌"
    local load_symbol="⚡"
    
    [[ "$blesh_status" == "0" ]] && blesh_symbol="✅"
    [[ "$completion_status" == "1" ]] && comp_symbol="✅"
    [[ "${SSOT_LAZY_MODULES:-1}" == "1" ]] && load_symbol="⏳"
    
    echo ""
    echo -e "${SSOT_DIM}┌─ Current Status ───────────────────┐${SSOT_RESET}"
    echo -e "${SSOT_DIM}│${SSOT_RESET}  Mode:      ${SSOT_BOLD}${mode}${SSOT_RESET}"
    echo -e "${SSOT_DIM}│${SSOT_RESET}  BLE.sh:    ${blesh_symbol}  (run: blesh)"
    echo -e "${SSOT_DIM}│${SSOT_RESET}  Tab Comp:  ${comp_symbol}  (Tab = complete)"
    echo -e "${SSOT_DIM}│${SSOT_RESET}  Modules:   ${load_symbol}  (lazy loaded)"
    echo -e "${SSOT_DIM}└────────────────────────────────────┘${SSOT_RESET}"
}

# Draw quick menu
ssot_quick_menu() {
    echo ""
    echo -e "${SSOT_CYAN}╭── Quick Mode Switch ───────────────╮${SSOT_RESET}"
    echo -e "${SSOT_CYAN}│${SSOT_RESET}  ${MODE_ICON_MINIMAL}  ${SSOT_BOLD}min${SSOT_RESET}    Fastest (basic only)"
    echo -e "${SSOT_CYAN}│${SSOT_RESET}  ${MODE_ICON_STANDARD}  ${SSOT_BOLD}std${SSOT_RESET}    Balanced + Tab comp"
    echo -e "${SSOT_CYAN}│${SSOT_RESET}  ${MODE_ICON_FULL}  ${SSOT_BOLD}full${SSOT_RESET}   All features + autocomplete"
    echo -e "${SSOT_CYAN}│${SSOT_RESET}                                    "
    echo -e "${SSOT_CYAN}│${SSOT_RESET}  ${SSOT_YELLOW}💡${SSOT_RESET}  ${SSOT_DIM}blesh = fancy autocomplete${SSOT_RESET}"
    echo -e "${SSOT_CYAN}│${SSOT_RESET}  ${SSOT_YELLOW}💡${SSOT_RESET}  ${SSOT_DIM}ssot-help = all commands${SSOT_RESET}"
    echo -e "${SSOT_CYAN}╰────────────────────────────────────╯${SSOT_RESET}"
}

# Mode switch functions with banner
ssot_min() {
    export SSOT_MODE=minimal
    echo -e "${SSOT_CYAN}Switching to MINIMAL mode...${SSOT_RESET}"
    exec bash --login
}

ssot_std() {
    export SSOT_MODE=standard
    echo -e "${SSOT_GREEN}Switching to STANDARD mode...${SSOT_RESET}"
    exec bash --login
}

ssot_full() {
    export SSOT_MODE=full
    echo -e "${SSOT_PURPLE}Switching to FULL mode...${SSOT_RESET}"
    exec bash --login
}

# Compact status (one-liner)
ssot_mini_status() {
    local mode="${SSOT_MODE:-std}"
    local blesh=""
    [[ "${SSOT_NO_BLESH:-1}" == "0" ]] && blesh="+blesh"
    echo -e "${SSOT_DIM}[${SSOT_MODE:0:3}${blesh}]${SSOT_RESET}"
}

# Prevent double-loading
if [[ -n "${_MSYS2_BANNER_LOADED:-}" ]]; then
    return 0
fi
_MSYS2_BANNER_LOADED=1

# Manual display function (call 'cup' to show)
cup() {
    # Prevent showing multiple times in same session
    [[ -n "${_CUP_SHOWN:-}" ]] && return 0
    _CUP_SHOWN=1
    ssot_banner
    ssot_status_box
    ssot_quick_menu
    echo ""
}

# Auto-display on login (if interactive and not quiet - ONCE only)
if [[ $- == *i* && -z "${SSOT_QUIET_LOGIN:-}" && -z "${SSOT_NO_BANNER:-}" && -z "${_MSYS2_WELCOME_SHOWN:-}" ]]; then
    _MSYS2_WELCOME_SHOWN=1
    cup
fi
