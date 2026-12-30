# ============================================================
# profiles/_common/bashrc.sh — Shared SSOT Bash Startup Engine
# ============================================================
# Sourced by profiles/<device>/.bashrc after setting default
# JOE_ENV / MY_DEVICE. Works identically across all devices
# and never fails on missing optional tools on fresh clones.
# ============================================================

_SSOT_RC_LOADING=1
unset _JOE_LOADED_IN_RC

export SSOT="${SSOT:-$HOME/$PROJECTS_DIR/ssot}"

# ── 1. Core Bash History & Window Options ──
HISTCONTROL=ignoreboth
shopt -s histappend 2>/dev/null || true
HISTSIZE=2000
HISTFILESIZE=4000
shopt -s checkwinsize 2>/dev/null || true
[[ "${JOE_ENV:-}" != "GIT-BASH" && "${JOE_ENV:-}" != "MSYS2" && -x /usr/bin/lesspipe ]] && eval "$(SHELL=/bin/sh lesspipe)"

# ── 2. Platform Locale & PATH Pre-setup ──
case "${JOE_ENV:-}" in
    TERMUX|MUMU|OPPO|ACODEX)
        export LC_ALL="C.UTF-8"
        export LC_CTYPE="C.UTF-8"
        export LANG="C.UTF-8"
        unset LC_COLLATE LC_MESSAGES LC_MONETARY LC_NUMERIC LC_TIME LC_PAPER LC_MEASUREMENT 2>/dev/null || true
        ;;
    GIT-BASH)
        for _gfw_p in "/usr/bin" "/mingw64/bin" "/mingw32/bin"; do
            [[ -d "$_gfw_p" ]] && case ":${PATH}:" in
                *:"$_gfw_p":*) ;;
                *) export PATH="$_gfw_p:$PATH" ;;
            esac
        done
        unset _gfw_p
        export MSYS="${MSYS:-winsymlinks:nativestrict}"
        ;;
    MSYS2)
        export MSYS="${MSYS:-winsymlinks:nativestrict}"
        ;;
esac

export TERM="${TERM:-xterm-256color}"

# ── 3. Load SSOT Runtime Helper ──
[[ -f "$SSOT/core/runtime/helper.sh" ]] && source "$SSOT/core/runtime/helper.sh" 2>/dev/null

# ── 4. Bash Line Editor (ble.sh — optional for autocomplete/history) ──
# Eager load if SSOT_NO_BLESH != 1, otherwise manual `blesh` command
if [[ $- == *i* && -f "$HOME/.local/share/blesh/ble.sh" && -z "${BLE_VERSION-}" ]]; then
    ble() {
        unset -f ble blesh 2>/dev/null
        source "$HOME/.local/share/blesh/ble.sh" --attach=none
        case "${JOE_ENV:-}" in
            TERMUX|MUMU|OPPO|ACODEX)
                ble/util/.test-C-locale() { return 0; }
                _ble_util_locale_broken=
                _ble_util_locale_broken_notified=
                ;;
        esac
        ble-attach 2>/dev/null
        echo "[ble.sh] Line editor enabled with autocomplete!"
    }
    
    # Auto-load if in full mode
    if [[ "${SSOT_NO_BLESH:-}" != "1" && "${SSOT_MODE:-}" == "full" ]]; then
        ble
    fi
fi

# ── 5. Bash Completion (lazy by default) ──
if [[ "${SSOT_BASH_COMPLETION:-}" == "1" || "${SSOT_MODE:-}" == "full" ]]; then
    # Eager load bash-completion
    if [ -r /usr/share/bash-completion/bash_completion ]; then
        . /usr/share/bash-completion/bash_completion
    elif [ -r /etc/bash_completion ]; then
        . /etc/bash_completion
    fi
else
    # Lazy load completion on first tab press
    _load_completion() {
        unset -f _load_completion complete 2>/dev/null
        if [ -r /usr/share/bash-completion/bash_completion ]; then
            . /usr/share/bash-completion/bash_completion
        elif [ -r /etc/bash_completion ]; then
            . /etc/bash_completion
        fi
    }
    # Define stub for common completion functions
    complete() {
        _load_completion
        command complete "$@"
    }
fi

# ── 6. Node Version Manager (NVM) — Universal Lazy-Load for Instant Startup ──
export NVM_DIR="$HOME/.nvm"
if [[ -d "$NVM_DIR" ]]; then
    _load_nvm() {
        unset -f nvm node npm npx _load_nvm 2>/dev/null
        [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
        [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
    }
    nvm()  { _load_nvm && nvm "$@"; }
    node() { _load_nvm && node "$@"; }
    npm()  { _load_nvm && npm "$@"; }
    npx()  { _load_nvm && npx "$@"; }
fi

# ── 7. Global Environment Manager (~/.local/bin/env -> ~/.env & ~/.env.secret) ──
# Preserve profile-pinned JOE_ENV / MY_DEVICE on Windows dual-shell (Git Bash vs MSYS2)
_profile_joe_env="${JOE_ENV:-}"
_profile_my_device="${MY_DEVICE:-}"
[[ -f "$HOME/.local/bin/env" ]] && source "$HOME/.local/bin/env"
if [[ "$_profile_joe_env" == "GIT-BASH" || "$_profile_joe_env" == "MSYS2" ]]; then
    export JOE_ENV="$_profile_joe_env"
    [[ -n "$_profile_my_device" ]] && export MY_DEVICE="$_profile_my_device"
fi
unset _profile_joe_env _profile_my_device

# ── 8. CRLF Self-Heal (non-Windows) & Single Load of joe.sh ──
if [[ "${JOE_ENV:-}" != "GIT-BASH" && "${JOE_ENV:-}" != "MSYS2" ]]; then
    if [[ -f "$SSOT/joe.sh" ]] && grep -qU $'\r' "$SSOT/joe.sh" 2>/dev/null; then
        sed -i 's/\r$//' "$SSOT/joe.sh"
        echo "⚠️  CRLF→LF: joe.sh (auto-fixed)" >&2
    fi
fi
if [[ -z "${_JOE_LOADED_IN_RC:-}" && -f "$SSOT/joe.sh" ]]; then
    _SSOT_LOADED=1
    source "$SSOT/joe.sh"
fi

# ── 9. Optional User & Companion Integrations (all safely guarded) ──
[[ -f "$HOME/.bash_aliases" ]] && source "$HOME/.bash_aliases"
[[ -f "$HOME/.openclaw-2/completions/openclaw.bash" ]] && source "$HOME/.openclaw-2/completions/openclaw.bash"
# ── 9b. Lazy third-party helpers (loaded on first use — ~1,100 lines saved) ──
_ssot_lazy_sim() {
    local _sim="${DICE_SIM_DIR:-${PROJECTS_DIR:-$HOME/projects}/simulator}"
    unset -f d-start dmenu gbb db run_deploy 2>/dev/null
    if [[ -f "$_sim/lib/alias.sh" ]]; then
        source "$_sim/lib/alias.sh"
    else
        echo "simulator not installed: $_sim/lib/alias.sh" >&2
        return 127
    fi
}
d-start()    { _ssot_lazy_sim; typeset -f d-start    >/dev/null && d-start "$@"; }
dmenu()      { _ssot_lazy_sim; typeset -f dmenu      >/dev/null && dmenu "$@"; }
gbb()        { _ssot_lazy_sim; typeset -f gbb        >/dev/null && gbb "$@"; }
db()         { _ssot_lazy_sim; typeset -f db         >/dev/null && db "$@"; }
run_deploy() { _ssot_lazy_sim; bash "${dice_dir:-${PROJECTS_DIR:-$HOME/projects}/dice-dashboard}/deploy.sh" "$@"; }
alias dst='d-start'
alias dmn='dmenu'

# Extra PATH additions (deduplicated)
for _extra_bin in \
    "$HOME/.local/bin" \
    "$HOME/.opencode/bin" \
    "$HOME/.local/lib/openclaw/bin" \
    "$HOME/.local/share/pnpm/bin" \
    "$HOME/AppData/Local/hermes/bin" \
    "$HOME/AppData/Local/Programs/Amazon/AWSCLIV2"
do
    if [[ -d "$_extra_bin" ]]; then
        case ":${PATH}:" in
            *:"$_extra_bin":*) ;;
            *) export PATH="$_extra_bin:$PATH" ;;
        esac
    fi
done
unset _extra_bin
[[ -d "$HOME/.local/share/pnpm" ]] && export PNPM_HOME="$HOME/.local/share/pnpm"

# ── 10. Restore TTY Sanity for WSL/USERLAND ──
if [[ "${JOE_ENV:-}" == "WSL" || "${JOE_ENV:-}" == "WSL2" || "${JOE_ENV:-}" == "USERLAND" ]]; then
    [[ -t 0 ]] && stty sane 2>/dev/null || true
fi

# ── 11. Show Welcome Banner (opt-in via SSOT_SHOW_BANNER=1) ──
if [[ $- == *i* && "${SSOT_SHOW_BANNER:-0}" == "1" && -z "${SSOT_QUIET_LOGIN:-}" && -z "${SSOT_NO_BANNER:-}" && -z "${_COMMON_BANNER_SHOWN:-}" ]]; then
    _COMMON_BANNER_SHOWN=1
    if [[ -f "$SSOT/core/banner.sh" ]]; then
        source "$SSOT/core/banner.sh" 2>/dev/null && ssot_welcome 2>/dev/null || true
    fi
fi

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

unset _SSOT_RC_LOADING _JOE_LOADED_IN_RC

unset SSOT_NO_BLESH
#SSOT_MODE=full