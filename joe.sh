#!/bin/bash
# ============================================================
# 🚀 JOE'S PERSONAL COMMAND CENTER — Main Entry Point (joe.sh)
# ============================================================
# Works across: TERMUX · MUMU · OPPO · WSL · WSL2 · GIT-BASH · MSYS2
# Both Bash 4+ and Zsh 5+ supported.
# ============================================================

# ── 0. Guard against double-sourcing during RC init ──
if [[ "${_SSOT_RC_LOADING:-0}" == "1" ]]; then
    if [[ "${_JOE_LOADED_IN_RC:-0}" == "1" ]]; then
        return 0 2>/dev/null || exit 0
    fi
    _JOE_LOADED_IN_RC=1
fi

# ── 1. Resolve SSOT root & load runtime helper ──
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

# ── 2. Detect JOE_ENV & configure shell mode ──
if [[ -z "${JOE_ENV:-}" ]]; then
    export JOE_ENV="$(_check_ -j 2>/dev/null)"
fi

if [[ -z "${SSOT_MODE:-}" ]]; then
    case "${JOE_ENV:-}" in
        GIT-BASH|MSYS2|MINGW*)
            export SSOT_MODE="standard"
            export SSOT_LAZY_MODULES="${SSOT_LAZY_MODULES:-1}"
            export SSOT_NO_BLESH="${SSOT_NO_BLESH:-1}"
            export SSOT_BASH_COMPLETION="${SSOT_BASH_COMPLETION:-1}"
            ;;
        TERMUX|MUMU|OPPO|ACODEX|REDMI)
            export SSOT_MODE="minimal"
            export SSOT_LAZY_MODULES="${SSOT_LAZY_MODULES:-0}"
            export SSOT_NO_BLESH="${SSOT_NO_BLESH:-1}"
            export SSOT_BASH_COMPLETION="${SSOT_BASH_COMPLETION:-0}"
            ;;
        WSL|WSL2)
            export SSOT_MODE="standard"
            export SSOT_LAZY_MODULES="${SSOT_LAZY_MODULES:-0}"
            export SSOT_NO_BLESH="${SSOT_NO_BLESH:-1}"
            export SSOT_BASH_COMPLETION="${SSOT_BASH_COMPLETION:-1}"
            ;;
        *)
            export SSOT_MODE="standard"
            export SSOT_LAZY_MODULES="${SSOT_LAZY_MODULES:-0}"
            ;;
    esac
fi

# ── 3. Module Loader ──
ssot_load_category() {
    local _cat="$1"
    local _cat_key="${_cat//-/_}"
    local _loaded_flag="_SSOT_CAT_${_cat_key}_LOADED"

    if [[ -n "${ZSH_VERSION:-}" ]]; then
        [[ "${(P)_loaded_flag:-}" == "1" ]] && return 0
    else
        [[ "${!_loaded_flag:-}" == "1" ]] && return 0
    fi

    local _mod_sh=""
    if [[ -d "$SSOT/modules/$_cat" ]]; then
        for _mod_sh in "$SSOT/modules/$_cat"/*.sh; do
            [[ -f "$_mod_sh" ]] || continue
            case "${_mod_sh##*/}" in
                00-fm-loader.sh|bash-manager.sh) continue ;;
            esac
            source "$_mod_sh" 2>/dev/null
        done
        eval "$_loaded_flag=1"
    fi
}

ssot_load() {
    # Reset per-load cache so `pp` / `refresh_shell` cleanly reloads modified files
    if [[ -n "${ZSH_VERSION:-}" ]]; then
        typeset -gA _SSOT_SOURCED_FILES=() 2>/dev/null || true
    else
        declare -gA _SSOT_SOURCED_FILES=() 2>/dev/null || true
    fi

    local -a eager_files=(
        "$SSOT/core/01-colors.sh"
        "$SSOT/core/00-env.sh"
        "$SSOT/core/ssh-config.sh"
        "$SSOT/core/ssh_toolkit.sh"
        "$SSOT/core/3worlds.sh"
        "$SSOT/core/aliases.sh"
        "$SSOT/core/loader.sh"
        "$SSOT/plugins/joe_theme/plugin.sh"
        "$SSOT/modules/file-manager/00-fm-loader.sh"
        "$SSOT/modules/personal/*.sh"
    )
    _check -f "eager_files" "source" 2>/dev/null

    # Personal shortcuts are always loaded eagerly (fast & used daily)
    ssot_load_category "personal"

    if [[ "${SSOT_LAZY_MODULES:-0}" == "1" ]]; then
        # Lazy stubs for heavy categories (Windows/MSYS2)
        sys()     { unset -f sys 2>/dev/null; ssot_load_category "system"; sys "$@" 2>/dev/null || echo "sys: use individual commands from system/*"; }
        backup()  { unset -f backup 2>/dev/null; ssot_load_category "system"; backup "$@"; }
        clean()   { unset -f clean 2>/dev/null; ssot_load_category "system"; clean "$@"; }
        pathx()   { unset -f pathx 2>/dev/null; ssot_load_category "system"; pathx "$@"; }
        tools()   { unset -f tools 2>/dev/null; ssot_load_category "system"; tools "$@"; }

        dev()     { unset -f dev 2>/dev/null; ssot_load_category "dev"; dev "$@" 2>/dev/null || echo "dev: tools loaded"; }
        gt()      { unset -f gt 2>/dev/null; ssot_load_category "dev"; gt "$@"; }
        wtf()     { unset -f wtf 2>/dev/null; ssot_load_category "dev"; wtf "$@"; }
        project() { unset -f project 2>/dev/null; ssot_load_category "dev"; project "$@"; }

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
        local _cat="" _extra_sh=""
        for _cat in system dev file-manager; do
            ssot_load_category "$_cat"
        done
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
}

ssot_load_all() {
    ssot_load_category "system"
    ssot_load_category "dev"
    ssot_load_category "personal"
    source "$SSOT/modules/file-manager/bash-manager.sh" 2>/dev/null
}

# ── 4. Shell Reload Helpers (pp / qpp / epp) ──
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
            -q|--quick) mode="quick"; shift ;;
            -e|--exec)  mode="exec"; shift ;;
            -h|--help)
                printf '%s\n' \
                    "Usage: refresh_shell [-q|--quick] [-e|--exec]" \
                    "  pp          ล้างจอ + reload shell ใหม่" \
                    "  qpp (-q)    source rc ใหม่แบบไม่ล้างจอ" \
                    "  epp (-e)    ล้างจอ + exec $shell_bin ใหม่ทั้งโปรเซส"
                return 0
                ;;
            *) shift ;;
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

# ── 5. Startup Execution ──
ssot_load
{
    unalias g 2>/dev/null || true
    case "$JOE_ENV" in
        TERMUX|MUMU|OPPO|REDMI)
            typeset -f rc_delete >/dev/null 2>&1 && rc_delete
            if [[ -n "${SSH_PORT:-}" ]] && ! pgrep -f "sshd.*-p.*${SSH_PORT}" >/dev/null 2>&1; then
                sshd -p "$SSH_PORT" >/dev/null 2>&1 || true
            fi
            ;;
    esac
} >/dev/null 2>&1

# Disable nounset after load (ble.sh compatibility)
set +u
