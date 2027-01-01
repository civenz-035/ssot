#!/bin/bash
# ============================================================
# 00-env.sh — Environment Variables & Paths (CANONICAL)
# ============================================================
# This is the SINGLE SOURCE OF TRUTH for all environment
# variables. Set by boot.sh Stage 2, after JOE_ENV detected.
#
# NOTE: Core paths (SCRIPTS_PATH, JOE_ENV, hpc, htm, hwsl,
# NODE_BIN, dbp, OPENCLAW_BIN) are set by boot.sh Stage 0.
# This file ONLY sets derived/secondary variables.
#
# All paths use variables from boot.sh (no hardcoded paths).
# This ensures it works across all environments: WSL, Termux,
# Linux, and Git Bash on Windows.
#
# Stage: 2 (after boot.sh Stage 0 and 00-bootstrap.sh)
# Dependencies: JOE_ENV, hpc, htm, hwsl, dbp, HOME, SCRIPTS_PATH
# ============================================================

# ============================================================
# ── 0. LOCAL SECRETS & OVERRIDES (SSOT) ──
# Loads private credentials and machine overrides.
# 1. Machine Config (local only, never in git/vault): ~/.env
# 2. Shared Secrets (decrypted from vault): ~/.env.secret
if [[ "${_SSOT_ENV_SOURCED:-0}" != "1" ]]; then
    if [[ -f "$HOME/.env" ]]; then
        source "$HOME/.env"
    elif [[ -f "${SSOT:-$HOME/projects/ssot}/.env" ]]; then
        source "${SSOT:-$HOME/projects/ssot}/.env"
    elif [[ -f "${SCRIPTS_PATH:-$HOME/projects/ssot}/.env" ]]; then
        source "${SCRIPTS_PATH:-$HOME/projects/ssot}/.env"
    fi

    if [[ -f "$HOME/.env.secret" ]]; then
        source "$HOME/.env.secret"
    elif [[ -f "${SSOT:-$HOME/projects/ssot}/.env.secret" ]]; then
        source "${SSOT:-$HOME/projects/ssot}/.env.secret"
    fi

    # Mark as loaded so a later source (e.g. ~/.local/bin/env) never reloads secrets
    _SSOT_ENV_SOURCED=1
fi

# ============================================================
# 1. WORKSPACE PATHS (PATH RESOLVED NODE MESH NETWORK) 
# ============================================================


case "$JOE_ENV" in
    TERMUX)
         export HTM="/data/data/com.termux/files/home"
         export HERMES_DIR="/data/data/com.termux/files/home/.hermes"
         export PYTHON_VENV="$HOME/.dash_venv/bin/activate"
         export SDCARD_PATH="/storage/emulated/0/"
         export NODE_HOST="termux"
         export PYTHON_BIN="/data/data/com.termux/files/usr/bin/python3.14"
         
         ;;
    MUMU)
         export HTM="/data/data/com.termux/files/home"
         export HERMES_DIR="/data/data/com.termux/files/home/.hermes"
         export PYTHON_VENV="$HOME/.dash_venv/bin/activate"
         export SDCARD_PATH="/storage/emulated/0/"
         export NODE_HOST="mumu"
         ;;
    OPPO)
         export HTM="/data/data/com.termux/files/home"
         export HERMES_DIR="/data/data/com.termux/files/home/.hermes"
         export PYTHON_VENV="$HOME/.dash_venv/bin/activate"
         export SDCARD_PATH="/storage/emulated/0/"
         export NODE_HOST="oppo"
         ;;
    ACODEX)
         export HTM="/data/data/com.termux/files/home"
         export NODE_HOST="acodex"
         ;;
	WSL)
		 export HTM="/data/data/com.termux/files/home"
         export HERMES_DIR="$HOME/.hermes"
         export PYTHON_VENV="$HOME/.venv/bin/activate"
         export NODE_HOST="wsl"
         export WIN_PATH="/mnt/"
         export HWSL="$HOME"
         export HWSL2="unseen"
         export PYTHON_BIN="$HOME/.local/bin/python3"
         export hpc="/mnt/c/Users/User"
         ;;
    WSL2)
		 export HTM="/data/data/com.termux/files/home"
         export HERMES_DIR="$HOME/.hermes"
         export PYTHON_VENV="$HOME/.venv/bin/activate"
         export NODE_HOST="wsl"
         export WIN_PATH="/mnt/"
         export HWSL="$HOME"
         export HWSL2="unseen"
         export PYTHON_BIN="$HOME/.local/bin/python3"
         export hpc="/mnt/c/Users/User"
         ;;
    LINUX)
		 export HTM="/data/data/com.termux/files/home"		
         export NODE_HOST="linux"
         export WIN_PATH="/mnt/"
         export HWSL="unseen"
         export HLX="$HOME"
         export hpc="/mnt/c/Users/User"
         ;;
    GIT-BASH|MSYS2)
         export HTM="/data/data/com.termux/files/home"
         export HERMES_DIR="$HOME/AppData/Local/hermes"
         export PYTHON_VENV="$HOME/.venv/bin/activate"
         export NODE_HOST="window"
         export WIN_PATH='/'
         export HWSL="//wsl.localhost/Ubuntu/home/usercivenz"
         export HWSL2="//wsl.localhost/Ubuntu-22.04/home/joez"
         export PYTHON_BIN="$HOME/AppData/Local/Programs/Python/Python39/python"
         export hpc="$HOME"
         export HLX="//wsl.localhost/archlinux/home/civenz"
         
         ;;
    *)
		 export HTM="/data/data/com.termux/files/home"
         export PYTHON_VENV="$htm/.dash_venv/bin/activate"
         export NODE_HOST="linux"
         ;;
esac

# ============================================================
# 1.5 DERIVED PATHS (per JOE_ENV) — migrated from joe.sh
# ============================================================
        
case "$JOE_ENV" in
    TERMUX)
        export DASHBOARD_DIR="$HOME/dashboard"
        export OBSIDIAN_VAULT="/storage/emulated/0/syncthing/hermes_vault"
        export home="$HOME"
        export MAIN_SYNC_DIR="$HOME/main_sync"
        export SSH_PORT=8022
        ;;
    MUMU)
        export DASHBOARD_DIR="$HOME/dashboard"
        export OBSIDIAN_VAULT="/storage/emulated/0/syncthing/hermes_vault"
        export home="$HOME"
        export MAIN_SYNC_DIR="$HOME/main_sync"
        export SSH_PORT=8020
        ;;
    OPPO)
        export DASHBOARD_DIR="$HOME/dashboard"
        export OBSIDIAN_VAULT="/storage/emulated/0/syncthing/hermes_vault"
        export home="$HOME"
        export MAIN_SYNC_DIR="$HOME/main_sync"
        export SSH_PORT=8023
        ;;
    REDMI)
        export DASHBOARD_DIR="$HOME/dashboard"
        export OBSIDIAN_VAULT="/storage/emulated/0/syncthing/hermes_vault"
        export home="$HOME"
        export MAIN_SYNC_DIR="$HOME/main_sync"
        export SSH_PORT=8024
        ;;
    ACODEX)
        export DASHBOARD_DIR="$HOME/dashboard"
        export home="$HOME"
        export MAIN_SYNC_DIR="$HOME/main_sync"
        export SSH_PORT=8021
        ;;
    WSL)
        export DASHBOARD_DIR="$HOME/dashboard"
        export OBSIDIAN_VAULT="$hpc/DESKTOP/obsidian/alphadev_vaults"
        export home="$HOME"
        export MAIN_SYNC_DIR="$hpc/DESKTOP/main_sync"
        export SSH_PORT=2222
        ;;
    WSL2)
        export DASHBOARD_DIR="$HOME/dashboard"
        export OBSIDIAN_VAULT="$hpc/DESKTOP/obsidian/alphadev_vaults"
        export home="$HOME"
        export MAIN_SYNC_DIR="$hpc/DESKTOP/main_sync"
        export SSH_PORT=2223
        ;;
    LINUX)
        export DASHBOARD_DIR="$HOME/dashboard"
        export home="$HOME"
        export MAIN_SYNC_DIR="$HOME/main_sync"
        export SSH_PORT=25
        ;;
    GIT-BASH|MSYS2)
        export DASHBOARD_DIR="$HWSL2/dashboard"
        export OBSIDIAN_VAULT="$hpc/DESKTOP/obsidian/alphadev_vaults"
        export MAIN_SYNC_DIR="$hpc/DESKTOP/main_sync"
        export home="$HOME"
        export SSH_PORT=2222
        ;;
    DICE-LAB)
        export OBSIDIAN_VAULT="$hpc/DESKTOP/obsidian/alphadev_vaults"
        export home="$HOME"
        export MAIN_SYNC_DIR="$hpc/DESKTOP/main_sync"
        export SSH_PORT=2223
        ;;
    *)
        export DASHBOARD_DIR="$HOME/dashboard"
        export home="$HOME"
        export MAIN_SYNC_DIR="$HOME/main_sync"
        export SSH_PORT=22
        ;;
esac


export WIN="win"
export WSL="wsl"
export WSL2="wsl2"
export h="${HOME#$HOME/\~}"  # -- display string ~ instead of long path of home dir
export PROJECTS_DIR="${PROJECTS_DIR:-$HOME/projects}"
export MATHS_HELPER_DIR="$PROJECTS_DIR/maths-helper"
export DICE_SIM_DIR="$PROJECTS_DIR/simulator"
export dsd="$DICE_SIM_DIR"
export _py=${PYTHON_BIN}
export hwsl=${HWSL}
export hwsl2=${HWSL2}
export ssot="$SSOT"
export profile=mom
export dpc="$hpc/Desktop"
export dtpc="$hpc/Desktop"          # compat alias ของ dpc
export hmp="${HERMES_DIR:-$HOME/.hermes}"   # AGENT.md: hmp = $HOME/.hermes
export HERMES_LOG_DIR="${HERMES_DIR}/logs"  # log dir สำหรับ tools/hermes.sh
export BRAVE_SEARCH_API_KEY="${BRAVE_SEARCH_API_KEY:-}"
export BRAVE_API_KEY="${BRAVE_API_KEY:-$BRAVE_SEARCH_API_KEY}"
export ALPHA_DIR="$msync/alpha-workspace"
export alpha=${ALPHA_DIR}
export storage="/storage/emulated/0/" # sdcard
export ais_fiber="${ais_fiber:-}"
export ais_phone="${ais_phone:-}"
export space="\u2003\u2003\u2003\u2003"
export bin="$HOME/.local/bin"
export pc_bin="$hpc/.local/bin"
export wsl_bin="$hwsl/.local/bin"
export wsl2_bin="$hwsl2/.local/bin"
export agent_dir="$PROJECTS_DIR/noneit-agent"
export agd="$agent_dir"



if [[ -n "${ZSH_VERSION:-}" ]]; then
    export _SHELL="zsh"
elif [[ -n "${BASH_VERSION:-}" ]]; then
    export _SHELL="bash"
else
    export _SHELL="${_SHELL:-${SHELL##*/}}"
fi
export _USER="${USER:-${USERNAME:-$(whoami 2>/dev/null)}}"

# ── Global constants migrated from joe.sh ──
export SCRIPTS_PATH="${SSOT:-$HOME/projects/ssot}"
export htm="/data/data/com.termux/files/home"   # Termux home (cross-env ref)
export OP_DIR="${HOME}"
export msync="${MAIN_SYNC_DIR}"
# SSH port registry (machine-independent constants)
export SSH_MUMU_PORT=8020
export SSH_TERMUX_PORT=8022
export SSH_OPPO_PORT=8023
export SSH_REDMI_PORT=8024
export SSH_ACODEX_PORT=8021
export SSH_WSL_PORT=2222
export SSH_WSL2_PORT=2223
export SSH_WIN_PORT=22
export pftermux="${SSOT}/profiles/termux"
export ptwsl="${SSOT}/profiles/wsl"
export pfmumu="${SSOT}/profiles/mumu"
export pfoppo="${SSOT}/profiles/oppo"
export pfredmi="${SSOT}/profiles/redmi"
export pfwin="${SSOT}/profiles/git-bash"
export SSH_DIR="$HOME/.ssh"
# ============================================================
# SupperBoom env
# ============================================================

export ssboom="${WIN_PATH}c/Users/User/Documents/mumusharedfolder/Screenshots"
export vdoboom="${WIN_PATH}c/Users/User/Documents/MuMuSharedFolder/VideoRecords"
export bk_vdoboom="${WIN_PATH}h/boom/VideoRecords"
export bk_ssboom="${WIN_PATH}h/boom/Screenshots"


# Dice Simulator — standalone repo (github.com/civenz-035/dice-simulator)
export DICE_SIM_DIR="${DICE_SIM_DIR:-$PROJECTS_DIR/simulator}"

# ============================================================
# 3. PYTHON & VIRTUAL ENVIRONMENT
# ============================================================


# Python activation script
export DASHBOARD_PYTHON="$PYTHON_VENV"

# Python I/O encoding
export PYTHONIOENCODING="utf-8"

# ============================================================
# 3.5 MATH HELPER DEFAULTS (used by m() in 00.1-function-tools.sh)
# ============================================================
# Excel-style: default 2 decimals, round-half-up
# (was :-0 which truncated everything to integers; matches maths.sh fallback)
export MATH_DEFAULT_SCALE="${MATH_DEFAULT_SCALE:-2}"
export MATH_DEFAULT_MODE="${MATH_DEFAULT_MODE:-round}"   # round | up | down

# ============================================================
# 3.6 AWS BEDROCK MANTLE PROXY (Proxy repo: $PROJECTS_DIR/bedrock-mantle-proxy)
# ============================================================
# Default values - can be overridden in ~/.env.secret
# Used by: $PROJECTS_DIR/bedrock-mantle-proxy, modules/opencode/opencode.sh
export BEDROCK_MANTLE_PROXY_DIR="${BEDROCK_MANTLE_PROXY_DIR:-$PROJECTS_DIR/bedrock-mantle-proxy}"
export BEDROCK_MANTLE_REGION="${BEDROCK_MANTLE_REGION:-ap-southeast-2}"
export BEDROCK_PROXY_HOST="${BEDROCK_PROXY_HOST:-${TAILSCALE_IP_DICE_LAB:-100.119.5.0}}"
export BEDROCK_PROXY_PORT="${BEDROCK_PROXY_PORT:-4098}"
export BEDROCK_PROXY_URL="${BEDROCK_PROXY_URL:-http://${BEDROCK_PROXY_HOST}:${BEDROCK_PROXY_PORT}}"
export BEDROCK_MANTLE_MODEL="${BEDROCK_MANTLE_MODEL:-deepseek.v3.1}"

# ============================================================
# 4. NODE & BUILD SETTINGS
# ============================================================

export NODE_COMPILE_CACHE=/var/tmp/openclaw-compile-cache

# ============================================================
# 5. OPENCLAW CONFIGURATION
# ============================================================

export OPENCLAW_ALLOW_INSECURE_PRIVATE_WS=1
export OPENCLAW_NO_RESPAWN=1
export CURRENT_OC_PROFILE="${CURRENT_OC_PROFILE:-None (Default)}"

# ============================================================
# 6. NODE REGISTRY & MESH NETWORK (Centralized in core/node-mesh.sh)
# ============================================================
if [[ -f "${SSOT:-$HOME/projects/ssot}/core/node-mesh.sh" ]]; then
    source "${SSOT:-$HOME/projects/ssot}/core/node-mesh.sh"
fi

# ============================================================
# EXPORTS COMPLETE — Ready for use in aliases and functions
# All paths are environment-aware and work across WSL, Termux, Linux, Git Bash
# ============================================================

# --- SHORT CUT FOR JOE-- #
export USDT_BEP20_BITKUB="${USDT_BEP20_BITKUB:-}"
export SOL_BITKUB="${SOL_BITKUB:-}"
export SOL_METAMAS="${SOL_METAMAS:-}"
export BTC_BITKUB="${BTC_BITKUB:-}"
export HOME_ADDRESS="${HOME_ADDRESS:-}"


# ============================================================
#--FB PAGE
# ============================================================

# - lookforward
export FACEBOOK_PAGE_TOKEN="${FACEBOOK_PAGE_TOKEN:-}"

export FACEBOOK_PAGE_ID="${FACEBOOK_PAGE_ID:-}"

# -- Shpee page คัดแต่สิ่งที่คุณคู้ควร
export SHOPEE_PAGE_TOKEN="${SHOPEE_PAGE_TOKEN:-}"

export SHOPEE_PAGE_ID="${SHOPEE_PAGE_ID:-}"

# ── OpenCode Go zen (Joe's preferred AI provider) ──
# Key pool: แยกตาม profile เพื่อกันปนกันและ track อายุการใช้งาน
# Schema: $OC_KEY_<PROFILE>    — secret (per-profile)
#         $OC_BASE_URL         — OpenCode Go API endpoint (shared)

# ของแม่ (mom) — key ใหม่ต่อวันที่ 2026-07-25
export OC_KEY_MOM="${OC_KEY_MOM:-}"

# ของพี่โจ (joe) — key เก่า ใช้ได้ปกติ
export OC_KEY_JOE="${OC_KEY_JOE:-}"

# OpenCode Zen (joe เท่านั้น — ใช้ Claude Sonnet)
export OC_KEY_ZEN="${OC_KEY_ZEN:-}"

# Shared endpoint
export OC_BASE_URL="https://opencode.ai/zen/go/v1"

# Aliases กลาง — backward compat (alias เก่าที่หลายไฟล์เรียกใช้)
# Profile เลือกคีย์: mom (default) | joe — ตั้ง AI_PROFILE=joe ใน ~/.env เพื่อสลับ
if [[ "${AI_PROFILE:-mom}" == "joe" ]]; then
    export OPENCODE_GO_API_KEY="$OC_KEY_JOE"
    export OPENCODE_API_KEY="$OC_KEY_JOE"
else
    export OPENCODE_GO_API_KEY="$OC_KEY_MOM"
    export OPENCODE_API_KEY="$OC_KEY_MOM"
fi
export OPENCODE_ZEN_API_KEY="$OC_KEY_ZEN"
export OPENCODE_GO_BASE_URL="$OC_BASE_URL"

# ============================================================
# BACKUP — Single Source of Truth for backup paths
# ============================================================
# Override per-env by exporting BACKUP_DIR before sourcing.
# Default: ~/backups (cross-platform: works on WSL, Termux, Git Bash)
# Used by: bkp / bkpi / bkpl / bkls in functions/00.1-function-tools.sh
# ============================================================
export BACKUP_DIR="${BACKUP_DIR:-$HOME/backups}"
[[ -d "$BACKUP_DIR" ]] || mkdir -p "$BACKUP_DIR" 2>/dev/null

# ============================================================
# 7. DEFAULT EDITOR (JOE_ENV-aware)
# ============================================================
# SSOT rule: ตั้ง EDITOR/VISUAL ตาม environment เพื่อให้ทุก tool
# (git commit, crontab -e, sudoedit, npm config edit) เรียก editor
# ที่ถูกต้องอัตโนมัติ
#
# Joe's typical flow:
#   Windows Git Bash → ssh WSL (tw) → joe.sh loads → EDITOR=micro
#   WSL/TERMUX  → micro    (GUI-feel terminal editor)
#   GIT-BASH    → code     (VS Code ที่มีอยู่บน Windows) — fallback
#   fallback    → nano
# ============================================================

case "$JOE_ENV" in
    WSL|TERMUX|MUMU|WSL2)
        if command -v micro >/dev/null 2>&1; then
            export EDITOR="micro"
            export VISUAL="micro"
        else
            export EDITOR="nano"
            export VISUAL="nano"
        fi
        ;;
    GIT-BASH|MSYS2)
        # micro.exe ติดตั้งยากบน Git Bash / MSYS2 → fallback เป็น VS Code
        if command -v code >/dev/null 2>&1; then
            export EDITOR="code --wait"
            export VISUAL="code --wait"
        elif command -v nano >/dev/null 2>&1; then
            export EDITOR="nano"
            export VISUAL="nano"
        else
            export EDITOR="notepad"
            export VISUAL="notepad"
        fi
        ;;
    *)
        export EDITOR="nano"
        export VISUAL="nano"
        ;;
esac
#-- Zshshell-setup



# -- crypto env (set actual values in ~/.env.secret)
export BEP20_BK="${BEP20_BK:-}"
export POL_BK="${POL_BK:-$BEP20_BK}"


# -- projectx env moved to 001-project-env.sh
_check -f "$ssot/core/001-project-env.sh" "source" 2>/dev/null




# ── Google Cloud / Gemini Enterprise defaults ──
export GOOGLE_CLOUD_PROJECT="${GOOGLE_CLOUD_PROJECT:-gen-lang-client-0021900495}"
export GOOGLE_CLOUD_LOCATION="${GOOGLE_CLOUD_LOCATION:-global}"
export GOOGLE_GENAI_USE_ENTERPRISE="${GOOGLE_GENAI_USE_ENTERPRISE:-True}"