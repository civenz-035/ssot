# ============================================================
# 🎲 DICE-LAB Profile — Ubuntu Server (Production/24-7)
# ============================================================
# Location: ~/ssot/profiles/dice-lab/.bashrc
# For: AWS Lightsail, Ubuntu Servers, Docker Hosts
# Features: Minimal mode, Docker tools, Project shortcuts
# ============================================================

# Resolve SSOT
if [[ -z "${SSOT:-}" ]]; then
    if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
        local _this="${BASH_SOURCE[0]}"
        [[ -L "$_this" ]] && _this=$(readlink -f "$_this" 2>/dev/null || realpath "$_this" 2>/dev/null || echo "$_this")
        SSOT="$(cd "$(dirname "$_this")/../.." 2>/dev/null && pwd)"
    else
        SSOT="$HOME/projects/ssot"
    fi
    export SSOT
fi

# Device identification
export MY_DEVICE="${MY_DEVICE:-dice-lab}"
export JOE_ENV="${JOE_ENV:-DICE-LAB}"

# === SERVER MODE: Minimal (fast, no fancy UI) ===
export SSOT_MODE="${SSOT_MODE:-minimal}"
export SSOT_LAZY_MODULES=1
export SSOT_NO_BLESH=1
export SSOT_BASH_COMPLETION=0
export SSOT_NO_WELCOME=1  # No banner for servers

# Load common profile
[[ -f "$SSOT/profiles/_common/bashrc.sh" ]] && source "$SSOT/profiles/_common/bashrc.sh"

# ============================================================
# 🎲 DICE-LAB Specific Shortcuts
# ============================================================

# Project locations
export BEDROCK_DIR="${HOME}/bedrock-mantle-proxy"
export WHATSAPP_DIR="${HOME}/whatsapp-gateway"
export DICE_DASHBOARD_DIR="${HOME}/simulator/dice-dashboard"

# Quick navigation
alias bed='cd "$BEDROCK_DIR"'
alias wa='cd "$WHATSAPP_DIR"'
alias dice='cd "$DICE_DASHBOARD_DIR"'
alias sim='cd "$HOME/simulator"'

# Project status commands
pstatus() {
    echo "🎲 DICE-LAB Project Status"
    echo "=========================="
    
    # Bedrock Proxy
    if [[ -d "$BEDROCK_DIR" ]]; then
        echo -e "\n📡 bedrock-mantle-proxy:"
        cd "$BEDROCK_DIR" && docker ps 2>/dev/null | grep -E "(bedrock|mantle)" || echo "   Not running (check: pm2 list)"
    fi
    
    # WhatsApp Gateway
    if [[ -d "$WHATSAPP_DIR" ]]; then
        echo -e "\n💬 whatsapp-gateway:"
        cd "$WHATSAPP_DIR" && pm2 list 2>/dev/null | grep -E "(whatsapp|gateway)" || echo "   Check: pm2 list"
    fi
    
    # Dice Dashboard
    if [[ -d "$DICE_DASHBOARD_DIR" ]]; then
        echo -e "\n🎲 dice-dashboard:"
        cd "$DICE_DASHBOARD_DIR" && docker ps 2>/dev/null | grep "dice" || echo "   Not running"
    fi
    
    echo ""
    echo "💡 Tips: bed | wa | dice  (jump to project)"
}

# Docker shortcuts (server uses Docker a lot)
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias dlog='docker logs -f'
alias dstats='docker stats --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}"'

# PM2 shortcuts (for Node.js services)
alias pml='pm2 list'
alias pmlog='pm2 logs'
alias pmrestart='pm2 restart'

# System monitoring (lightweight for servers)
alias mem='free -h'
alias disk='df -h'
alias cpu='top -bn1 | grep "Cpu(s)"'

# Quick commands
alias update='sudo apt update && sudo apt upgrade -y'
alias myip='curl -s ifconfig.me && echo'

# Server safety: no rm -rf accidents
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# ============================================================
# 🎲 Dice Lab Welcome (minimal, for servers)
# ============================================================
dice_welcome() {
    [[ -n "${SSOT_QUIET:-}" ]] && return
    
    echo ""
    echo "🎲 DICE-LAB Server ($(hostname))"
    echo "   Ubuntu $(lsb_release -rs 2>/dev/null || echo 'Unknown') | $(uptime -p 2>/dev/null || uptime)"
    echo ""
    echo "   Projects: bed | wa | dice"
    echo "   Docker:   dps | dlog | dstats"
    echo "   Status:   pstatus"
    echo ""
}

# Show welcome (once per session)
if [[ $- == *i* && -z "${_DICE_WELCOME_SHOWN:-}" ]]; then
    _DICE_WELCOME_SHOWN=1
    dice_welcome
fi
