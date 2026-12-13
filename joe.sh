#!/bin/bash
# ============================================================
# 🚀 JOE'S PERSONAL COMMAND CENTER — Main Entry Point (joe.sh)
# ============================================================
# Works across: TERMUX · MUMU · OPPO · WSL · WSL2 · GIT-BASH · MSYS2 · ACODEX · USERLAND
# Both Bash 4+ and Zsh 5+ supported.
# ============================================================
# Features: Lazy Module Loading + Cute Banner + Multi-Mode
# ============================================================

# Mark loaded during RC init so legacy ~/.local/bin/env + .bashrc never double-source
if [[ "${_SSOT_RC_LOADING:-0}" == "1" ]]; then
    if [[ "${_JOE_LOADED_IN_RC:-0}" == "1" ]]; then
        return 0 2>/dev/null || exit 0
    fi
    _JOE_LOADED_IN_RC=1
fi

# ── Step 0: Resolve SSOT root & load core runtime helper ──
if [[ -z "${SSOT:-}" ]]; then
    if [[ -n "${ZSH_VERSION:-}" ]]; then
        _joe_self="${(%):-%x}"
    elif [[ -n "${BASH_SOURCE[0]:-}" ]]; then
        _joe_self="${BASH_SOURCE[0]}"
    else
        _joe_self="$HOME/ssot/joe.sh"
    fi
    SSOT="$(cd "$(dirname "$_joe_self")" 2>/dev/null && pwd)"
    export SSOT="${SSOT:-$HOME/ssot}"
    unset _joe_self
fi

if ! typeset -f _check >/dev/null 2>&1; then
    [[ -f "$SSOT/core/runtime/helper.sh" ]] && source "$SSOT/core/runtime/helper.sh"
fi

# ── Step 1: Detect JOE_ENV & Auto-Configure Mode ──
# Respects existing JOE_ENV pinned in ~/.env
if [[ -z "${JOE_ENV:-}" ]]; then
    export JOE_ENV="$(_check_ -j 2>/dev/null)"
fi

# Auto-detect optimal mode based on environment
if [[ -z "${SSOT_MODE:-}" ]]; then
    case "${JOE_ENV:-}" in
        GIT-BASH|MSYS2|MINGW*)
            export SSOT_MODE="${SSOT_MODE:-standard}"
            # Lazy modules ON for Windows shells — process spawn on MSYS is expensive
            export SSOT_LAZY_MODULES="${SSOT_LAZY_MODULES:-1}"
            export SSOT_NO_BLESH="${SSOT_NO_BLESH:-1}"
            export SSOT_BASH_COMPLETION="${SSOT_BASH_COMPLETION:-1}"
            ;;
        TERMUX|MUMU|OPPO|ACODEX|REDMI)
            export SSOT_MODE="${SSOT_MODE:-minimal}"
            export SSOT_LAZY_MODULES="${SSOT_LAZY_MODULES:-0}"
            export SSOT_NO_BLESH="${SSOT_NO_BLESH:-1}"
            export SSOT_BASH_COMPLETION="${SSOT_BASH_COMPLETION:-0}"
            ;;
        WSL|WSL2)
            export SSOT_MODE="${SSOT_MODE:-standard}"
            export SSOT_LAZY_MODULES="${SSOT_LAZY_MODULES:-0}"
            export SSOT_NO_BLESH="${SSOT_NO_BLESH:-1}"
            export SSOT_BASH_COMPLETION="${SSOT_BASH_COMPLETION:-1}"
            ;;
        *)
            # Default for unknown
            export SSOT_MODE="${SSOT_MODE:-standard}"
            export SSOT_LAZY_MODULES="${SSOT_LAZY_MODULES:-0}"
            ;;
    esac
fi

# ── Step 2: CRLF Self-Heal (protects against Windows/Syncthing CRLF injection) ──
# Runs max once per hour to avoid slowing startup
crlf() {
    if [[ "$JOE_ENV" == "GIT-BASH" || "$JOE_ENV" == "MSYS2" ]]; then
        return 0  # Skip on Windows (often slow grep)
    fi
    
    local _crlf_marker="${XDG_CACHE_HOME:-$HOME/.cache}/ssot_crlf_last_run"
    local _run_crlf=0
    
    # Check if we should run (once per hour or if marker doesn't exist)
    if [[ ! -f "$_crlf_marker" ]]; then
        _run_crlf=1
    elif [[ "$(find "$_crlf_marker" -mmin +60 2>/dev/null)" ]]; then
        _run_crlf=1
    fi
    
    if [[ "$_run_crlf" == "1" ]] && command -v grep >/dev/null 2>&1 && command -v sed >/dev/null 2>&1; then
        local _crlf_files="" _crlf_count=0 _f=""
        _crlf_files="$(grep -rlU $'\r' "$SSOT" --include="*.sh" 2>/dev/null)"
        if [[ -n "$_crlf_files" ]]; then
            while IFS= read -r _f; do
                [[ -f "$_f" ]] || continue
                sed -i 's/\r$//' "$_f"
                _crlf_count=$((_crlf_count + 1))
            done <<< "$_crlf_files"
            echo "⚠️  CRLF auto-fixed: ${_crlf_count} file(s) → LF" >&2
        fi
        # Update timestamp
        mkdir -p "$(dirname "$_crlf_marker")"
        touch "$_crlf_marker"
    fi
}

# ── Step 3: Auto-start SSH daemon (stderr only — p10k instant-prompt safe) ──
auto_start_ssh() {
    if [[ "$JOE_ENV" == "WSL" || "$JOE_ENV" == "WSL2" ]]; then
        if ! service ssh status >/dev/null 2>&1; then
            sudo service ssh start >/dev/null 2>&1 \
                && { command -v cn &>/dev/null && cn 10 b "SSH Service (WSL) started." >&2; } \
                || { command -v cn &>/dev/null && cn 9 b "Failed to start SSH Service." >&2; }
        else
            command -v cn &>/dev/null && cn 10 bi "ssh activated port : ${SSH_PORT}" >&2
        fi
    elif [[ "$JOE_ENV" == "TERMUX" || "$JOE_ENV" == "MUMU" || "$JOE_ENV" == "OPPO" || "$JOE_ENV" == "REDMI" ]]; then
        if ! pgrep -f "sshd.*-p.*${SSH_PORT}" >/dev/null 2>&1; then
            sshd -p "$SSH_PORT" >/dev/null 2>&1 \
                && { command -v cn &>/dev/null && cn 10 b "SSH Daemon started on port ${SSH_PORT}." >&2; } \
                || { command -v cn &>/dev/null && cn 9 b "Failed to start sshd on port ${SSH_PORT}." >&2; }
        else
            command -v cn &>/dev/null && cn 10 bi "ssh activated port : ${SSH_PORT}" >&2
        fi
    elif [[ "$JOE_ENV" != "GIT-BASH" && "$JOE_ENV" != "MSYS2" ]]; then
        if [[ -x /usr/sbin/sshd ]] && ! pgrep -f "sshd.*-p.*${SSH_PORT}" >/dev/null 2>&1; then
            /usr/sbin/sshd -p "$SSH_PORT" >/dev/null 2>&1 || true
        fi
    fi
}

# ── Step 4: Canonical Module Loader ──
# Simple category-based lazy loader - loads whole category on first use
# Usage: _ssot_load_category <category>
ssot_load_category() {
    local _cat="$1"
    local _mod_sh=""
    
    # Skip if already loaded this session
    local _cat_key="${_cat//-/_}"
    local _loaded_flag="_SSOT_${_cat_key^^}_LOADED"
    [[ "${!_loaded_flag:-}" == "1" ]] && return 0
    
    if [[ -d "$SSOT/modules/$_cat" ]]; then
        for _mod_sh in "$SSOT/modules/$_cat"/*.sh; do
            [[ -f "$_mod_sh" ]] || continue
            [[ "${_mod_sh##*/}" == "00-fm-loader.sh" || "${_mod_sh##*/}" == "bash-manager.sh" ]] && continue
            source "$_mod_sh" 2>/dev/null
        done
        
        # Mark as loaded
        eval "$_loaded_flag=1"
    fi
}

ssot_load() {
    if ! typeset -f _check >/dev/null 2>&1; then
        [[ -f "$SSOT/core/runtime/helper.sh" ]] && source "$SSOT/core/runtime/helper.sh"
    fi

    # Reset per-load cache so `pp` / `refresh_shell` cleanly reloads modified files
    if [[ -n "${ZSH_VERSION:-}" ]]; then
        typeset -gA _SSOT_SOURCED_FILES=() 2>/dev/null || true
    else
        declare -gA _SSOT_SOURCED_FILES=() 2>/dev/null || true
    fi

    local SHOW_LOAD="${1:-}"
    local EAGER_LOAD="${2:-}"
    if [[ -z "$EAGER_LOAD" ]]; then
        # SSOT_LAZY_MODULES=1 (Windows shells) → stubs only; otherwise eager
        if [[ "${SSOT_LAZY_MODULES:-0}" == "1" ]]; then
            EAGER_LOAD=false
        else
            EAGER_LOAD=true
        fi
    fi
    
    # Core files always loaded eagerly (essential - ~3,000 lines)
    local -a eager_files=(
        "$SSOT/core/01-colors.sh"
        "$SSOT/core/00-env.sh"
        "$SSOT/core/ssh-config.sh"
        "$SSOT/core/ssh_toolkit.sh"
        "$SSOT/core/3worlds.sh"
        "$SSOT/core/aliases.sh"
        "$SSOT/core/loader.sh"
        "$SSOT/plugins/joe_theme/plugin.sh"
    )

    # Always eager-load minimal file-manager (needed for basic cd/ls)
    if [[ -f "$SSOT/modules/file-manager/00-fm-loader.sh" ]]; then
        eager_files+=("$SSOT/modules/file-manager/00-fm-loader.sh")
    fi

    _check -f "eager_files" "source" 2>/dev/null

    # Define lazy-load triggers (only if not eager loading)
    if [[ "$EAGER_LOAD" != "true" ]]; then
        # System tools - load on first use
        sys()       { unset -f sys 2>/dev/null; ssot_load_category "system"; sys "$@" 2>/dev/null || echo "sys: use individual commands from system/*"; }
        backup()    { unset -f backup 2>/dev/null; ssot_load_category "system"; backup "$@"; }
        clean()     { unset -f clean 2>/dev/null; ssot_load_category "system"; clean "$@"; }
        pathx()     { unset -f pathx 2>/dev/null; ssot_load_category "system"; pathx "$@"; }
        tools()     { unset -f tools 2>/dev/null; ssot_load_category "system"; tools "$@"; }
        
        # Dev tools - load on first use
        dev()       { unset -f dev 2>/dev/null; ssot_load_category "dev"; dev "$@" 2>/dev/null || echo "dev: tools loaded"; }
        gt()        { unset -f gt 2>/dev/null; ssot_load_category "dev"; gt "$@"; }
        wtf()       { unset -f wtf 2>/dev/null; ssot_load_category "dev"; wtf "$@"; }
        project()   { unset -f project 2>/dev/null; ssot_load_category "dev"; project "$@"; }
        
        # Personal tools - load on first use
        jf()        { unset -f jf 2>/dev/null; ssot_load_category "personal"; jf "$@"; }
        js()        { unset -f js 2>/dev/null; ssot_load_category "personal"; js "$@"; }
        joe_help()  { unset -f joe_help 2>/dev/null; ssot_load_category "personal"; joe_help "$@"; }
        video_cut() { unset -f video_cut 2>/dev/null; ssot_load_category "personal"; video_cut "$@"; }
        sound_cut() { unset -f sound_cut 2>/dev/null; ssot_load_category "personal"; sound_cut "$@"; }
        
        # File manager - loads bash-manager (largest file) on demand
        fm() {
            unset -f fm 2>/dev/null
            source "$SSOT/modules/file-manager/bash-manager.sh" 2>/dev/null
            if typeset -f bash_manager >/dev/null 2>&1; then
                bash_manager "$@"
            else
                echo "Error: bash_manager not loaded" >&2
                return 1
            fi
        }
    else
        # Eager load all modules (bash-manager.sh stays lazy via 00-fm-loader.sh)
        for _cat in system dev file-manager personal; do
            ssot_load_category "$_cat"
        done
        if [[ -d "$SSOT/modules" ]]; then
            local _extra_sh=""
            for _extra_sh in "$SSOT"/modules/*/*.sh; do
                [[ -f "$_extra_sh" ]] || continue
                case "${_extra_sh##*/}" in
                    install.sh|install-*.sh|setup-*.sh|bedrock-cli.sh) continue ;;
                esac
                case "$_extra_sh" in
                    "$SSOT/modules/system/"*|"$SSOT/modules/dev/"*|"$SSOT/modules/file-manager/"*|"$SSOT/modules/personal/"*) continue ;;
                esac
                source "$_extra_sh" 2>/dev/null
            done
        fi
    fi

    # Optional visual load
    if [[ -n "${SHOW_LOAD}" && "${SHOW_LOAD}" =~ ^(true|1|yes)$ ]]; then
        local -a basen_files=()
        local sf="" f_name=""
        
        # Show eager-loaded files
        for sf in "${eager_files[@]}"; do
            if [[ -f "$sf" ]]; then
                f_name="${sf##*/}"
                basen_files+=("[eager] $f_name")
            fi
        done
        
        for file_name in "${basen_files[@]}"; do
            printf "  %s\n" "$file_name"
        done
    fi
    
    # Banner auto-show is now handled by _common/bashrc.sh to prevent double-loading
}

# Command to force-load all lazy modules
ssot_load_all() {
    echo "Loading all lazy modules..." >&2
    ssot_load_category "system"
    ssot_load_category "dev"
    ssot_load_category "personal"
    source "$SSOT/modules/file-manager/bash-manager.sh" 2>/dev/null
    echo "All modules loaded." >&2
}

# ── Step 5: Global Shell Reload Helpers (pp / qpp / epp) ──
#   pp  (default) : Mode 1 — ล้างจอแล้ว reload rc ใหม่ทั้งหมด
#   qpp (-q)      : Mode 2 — source rc ใหม่อัปเดตที่เพิ่งแก้โดยไม่ล้างจอ
#   epp (-e)      : ล้างจอแล้ว exec shell ใหม่ทั้งโปรเซส
refresh_shell() {
    local mode="full"
    local rc_file="$HOME/.bashrc"
    local shell_bin="bash"

    if [[ -n "${ZSH_VERSION:-}" ]]; then
        rc_file="$HOME/.zshrc"
        shell_bin="zsh"
    fi

    while (( $# > 0 )); do
        case "$1" in
            -q|--quick)
                mode="quick"
                shift
                ;;
            -e|--exec)
                mode="exec"
                shift
                ;;
            -p|--profile|-l|--load)
                LOAD_LIST="${2:-}"
                shift 2
                ;;
            -h|--help)
                printf '%s\n' \
                    "Usage: refresh_shell [-q|--quick] [-e|--exec] [-l|--load LIST]" \
                    "  pp          ล้างจอ + reload shell ใหม่" \
                    "  qpp (-q)    source rc ใหม่แบบไม่ล้างจอ" \
                    "  epp (-e)    ล้างจอ + exec $shell_bin ใหม่ทั้งโปรเซส"
                return 0
                ;;
            *)
                LOAD_LIST="${1:-}"
                shift
                ;;
        esac
    done

    case "$mode" in
        quick)
            if [[ -f "$rc_file" ]]; then
                source "$rc_file"
            else
                source "$SSOT/joe.sh"
            fi
            ;;
        exec)
            clear
            exec "$shell_bin"
            ;;
        full)
            clear
            unset _COMMON_BANNER_SHOWN
            if [[ -f "$rc_file" ]]; then
                source "$rc_file"
            else
                source "$SSOT/joe.sh"
            fi
            ;;
    esac
}
alias pp='refresh_shell'
alias qpp='refresh_shell -q'
alias epp='refresh_shell -e'

# ── Step 6: Startup Execution (silent — p10k instant-prompt safe) ──
ssot_load "${LOAD_LIST:-}"
{
    unalias g 2>/dev/null || true
    case "$JOE_ENV" in
        TERMUX|MUMU|OPPO) rc_delete ;;
    esac
    unset LOAD_LIST
    auto_start_ssh
    crlf
} >/dev/null 2>&1


export AWS_BEARER_TOKEN_BEDROCK="bedrock-api-key-YmVkcm9jay5hbWF6b25hd3MuY29tLz9BY3Rpb249Q2FsbFdpdGhCZWFyZXJUb2tlbiZYLUFtei1BbGdvcml0aG09QVdTNC1ITUFDLVNIQTI1NiZYLUFtei1DcmVkZW50aWFsPUFTSUFSWlg2Q1ZKVkY1UzcyVENCJTJGMjAyNjEyMDQlMkZhcC1zb3V0aGVhc3QtMiUyRmJlZHJvY2slMkZhd3M0X3JlcXVlc3QmWC1BbXotRGF0ZT0yMDI2MTIwNFQyMzU2NTdaJlgtQW16LUV4cGlyZXM9NDMyMDAmWC1BbXotU2VjdXJpdHktVG9rZW49SVFvSmIzSnBaMmx1WDJWakVNRCUyRiUyRiUyRiUyRiUyRiUyRiUyRiUyRiUyRiUyRndFYURtRndMWE52ZFhSb1pXRnpkQzB5SWtjd1JRSWdkdU1OWVhKQ3ZlNFBoaUd0SnlrTU1yUlluVnllMDFhSmp2SVJkc1hEQnZVQ0lRREJwM0ZVVG5YY3VQZjhzamhySW0xbDJCQmIxUjhQUDJZS1hOUWlETzFPJTJGeXEzQ2dpSiUyRiUyRiUyRiUyRiUyRiUyRiUyRiUyRiUyRiUyRjhCRUFBYURERXlOREF4TXpFMk1UQTJOaUlNMXJOaGl3aEdkRWFoaURBdUtvc0tiUmdUNzdzSGNHYjNpJTJGaHk0MjlSS3JTTURtOUNKTE9ab0YlMkJ2RmZUQk42QyUyRkNaNFBBWEJuUmpjcUMzOHJaMVVsUVQ5RXdiMk1KR1JTdXh1NzdxNnBEYVZIYWxHVHE5SG9NS1M1TmVZU1FqQ0pUbTFBYSUyQnlzenQyQU42JTJGWkRyYk1tQnYwaFBacjNBOEFid0ZxQkhWNGdMNkJrV1Nsc2loOWxuM2hnJTJGbG9JVXhHc3hGS1JZbzJ6QkVLVVZnMGxGZDlpQWZvTHA2Tm1sY0I3d092TmdJalNIRG53eVFnOWsxTlJwNDI0c2h0bGZmc2FOT1lxZXhmQllONDVrUXFrWmNvR29qWkFSViUyQlVtJTJGb3R1ZlBTaElIcElNU0szY21pOEdYZDhxZEE3emVSN202N3JUTTZTNzNzWHBvZ1h5emJLclNCdHVJdWhBM3ZUbmhha1FLZkRHblhuTWdKUUx0TDJOeHBpSHlLWGlMMnFlQW82MDFlcU9oRjlyaHZlJTJGQm5SY2hLTVpoRDBEVGJBaWNpWGNHWW5KandIZFN5M1JvSjYyTXhzZVU3YTZzQzh2N1JGQnRZWndyc2hHdkk1YXE0QyUyQjBneTF4MEhWeE4zZnBidmpyZUx1N21yJTJCMWZWQUtSOHkxTmNnN1gyNE1IVlkwOXhXcWJOY0xnRUtWbTV6dGEzeG5Id1BybElUN0tpV1FXWTNZZzNkcENRRnBiMVoyV1ZQanNXNFFTV2JOSzQyUVZrdzQ0NzlRVG9zRVZvMGt0UGF4MXE5UzhQMDJ6c201JTJCMHhmNXpYbWlOWHg2Rjc5MXRtOGkxT0F3aDN0R2FpZDdDUEZTdzZuUU1CbzlNcHMwY1U3eTZnOTZ4YlBKM3Y2RGhlOVE5TmFTMk5ZUmlybm9aamxOJTJGb0JLd1YlMkZCVCUyRjRxRDJrMEIzSkMzaHZsRTAybk5nRHVHM1JZVXZEOUxXMnNDS01TUlVuZE1wMUFQb3RjZG5WZ2JobXR6Q0JrQllsSW9WWUQlMkZuNk9VR0ZSTCUyRkUzMGdyNHBSTUhhTVJnVUNYbU1kU1MwOTFGOTJGd3FUNm1sbGlaMndpaHM0ZE5VeWdLNkZwNnlXZyUyQkpPaE9sa3JwMjhMR0RZWXNSSVZRNzZyQ2olMkJWSGdRSm42bjQwUzQ4cmVKcFJya1N1Sk1uWThHWUFpM3ZURyUyQjhoNkdPTHQwRmJ0azA2RjdwRDRleFF3YW1ad3ElMkJJS3IySTJwcDJLVmtodG5wb0VlVVBSRXNrd3AlMkJhMmpRQ0lNQ2dlbVBTZVJpMDJWMlNTS3Z5MHJIM0tBc0FieU1ENUpCSEdYUGRkWkdpb293Sk00azlOWW56WmZPRFhPUjdhSHoxNE9iR2ZLQSUyRmlpSkE2Z0pnTlVaN2VWSGhEdEFWN214WWtpZUtkaGxsMFRmalpHME05QkZuSmM4bmsxNTF0WktjV092c3h6V2E0RERYWjYxaktvZTRtOHR3cmlkJTJGNE9nUWR4cXB6cjc2UVRDR1VwVTNqOTF2TGRLQyUyRjVYSVhaa1NvaWU2em9FM3BDSzB5UXE1SUN2UnB0Z013bFB0SnFJcGltRWNMMEdFOGdSaFZtUlU4UTg1MXIydkl4JTJGbDVVZ1p5YWVzbjNnbFBIMmpYRWIlMkY5cXpEbWpSMHZhVXJoWXBjdllaNm5PdUhZanZIT2xoRWhSbUt2ZTZaUlllcElROXclMkI3Q3pJcUNvNGNsclNSdVZUQkZhM0Uxb2d4SjM3MmtudFBrazRoeThuUVIya250QU5WbnBRQWM3R3p4S29nc0NhV0NVbjNVR2pWT3JoNmlTSm54ZDVQMHcyMkYxSlIwaGM0NUplJTJCY3ByJTJCQmxxR3prTWYxdGUlMkZJV2x2d2JoRW1qWDJlSHBxWDVVM1pVR21GQ09qeTE4R1JRZXo4bGklMkI5UmtEWWhIUjZuJTJCWWE1ejJKVVVzcUVnVnVQNDNMVGhmOU8lMkJGWDlqNmc0T2NiREcybkVIZkdaJTJCSWZyaUlmdG4xQnI4eGloJTJGb3dsaHVqVTB0N1pxQ0hURDF0Uk1LcUxoNXZzRFZVSTd4U0pWb1NCYkNhOTRsb1JYUlZIUHYxSEMyM3I4cEthOXJ1a1lwd3B2dWUyaHF6S2xKZmFpTG1Vck0yN0twejB4bzhwMFJWRWpsenVpdkdINFlidU9TYXU1MSUyQjc0Q1BoVCUyRjc1R2l5Q0t5bjJNZnlKM3pTQnIzYll1b1ZqaENsbmhyJTJGTXN2cGZYNGFTdVZnZG9WbFNmRzJJSkh6YzgyeGlIQjUzanBXWG5CTW1XJTJGc3BXa1l3eDJqdGt0OXdTZ3NnekNNcHMzWUJqcm5BdEl0eXhTelRuNXNpbXlNUmFpVkpaMndnZG54MldvdFBkQ2pZSXZVVmdMQ2d6eHFkZ29GSkpQbnQzTmRHMG1xREJGejl0MnFjZWlSQjJPeUxIbjhLRTN2djhITFRNMXBBUWJ5dDAxMWdiaVhPeUVwc21TSU5sSlVsZWZqVHVmSnNpcFFnaEMwNDQlMkZMZDZUeWhJWlV5SXlIN1Izb2U1eXQ5OFh6SVFMc3FGTUFuJTJCYXYxemhhcnV4YlRneFFiNDAzUWhaVkI1NiUyQm8zYjB1SzkxOVhReDJnbmZ1VlNWUVF2RkdXU1Rwa1A0NzNjMllRNEgzN0pqUzl0ODNkTE9QRFpYN3M2d0JmcmM0U0VRWll0WVZsRVpveERuQjVrUnBqWk9FQko0JTJCcHJ4Z2V2ampyNkJxZXMwejhKWHdXRm5hQWJBdUJXMUVmYk51ekg0eDBnOXhKdHdGN3NHak9VVHNqNTJEZzhhUzlsbFdSWlBTTVF4SUl3M0h5dUJjaXZIUSUyRkxSSk1FSSUyQmExY0RNM3VXZmJlaEVFRTViV1dicWFUVXFUdDIlMkZFaSUyRldaM3AwRktEeWsxc1QwTUNxc1NPQW1uWGUlMkZNbHRJWXROV1hQNXl0MDI0UURjU3olMkZLM3Z4R1NIWGVsNCZYLUFtei1TaWduYXR1cmU9Y2EzOGIwMWMxYzkxMDM3Y2U3MWZmYzllMDE5MDc0OGUxNGI2YTRmYjlkNTI5NmU5NjQ1OTE2MWQ4ZDdkODUyNCZYLUFtei1TaWduZWRIZWFkZXJzPWhvc3QmVmVyc2lvbj0x"
# Disable nounset after load (ble.sh compatibility)
set +u
