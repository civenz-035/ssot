#!/bin/bash
# ============================================================
# core/runtime/helper.sh — SSOT Core Runtime & Shell Helpers
# ============================================================
_HELPER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)"
_HELPER_SSOT="${SSOT:-$(cd "$_HELPER_DIR/../.." 2>/dev/null && pwd)}"
if ! command -v _color_render >/dev/null 2>&1; then
    if [[ -f "$_HELPER_SSOT/core/01-colors.sh" ]]; then
        source "$_HELPER_SSOT/core/01-colors.sh" 2>/dev/null
    fi
fi
unset _HELPER_DIR _HELPER_SSOT
# ==========================================
# 🚩 VERBOSE FLAG — ควบคุม debug output ของ auto_source / find_unsource_func
#
#   SSOT_VERBOSE=1   → debug mode  : แสดง 🔍 Searching / ✅ Sourced ทุก message
#   SSOT_VERBOSE=0   → silent mode : เงียบ (everyday use, default)
#
# Toggle on-the-fly:
#   export SSOT_VERBOSE=1   # เปิด debug
#   export SSOT_VERBOSE=0   # ปิด  (หรือ unset SSOT_VERBOSE)
# ==========================================
: "${SSOT_VERBOSE:=0}"   # default = silent

# _vlog — print iff SSOT_VERBOSE=1  (to stderr to not pollute subshell capture)
_vlog() { [[ "${SSOT_VERBOSE:-0}" == "1" ]] && echo "$@" >&2; }

# -- shared primitives (checker.sh carries guarded copies so it runs standalone) --
# Elements of array variable <name>, one per line. rc=1 when <name> is not an array.
_ssot_array_items() {
    local _n="${1:-}"
    [[ -n "$_n" ]] || return 1
    if [[ -n "${ZSH_VERSION:-}" ]]; then
        [[ "$(eval 'echo ${(tP)_n}')" == *array* || "$(eval 'echo ${(tP)_n}')" == *association* ]] || return 1
        eval 'printf "%s\n" "${(@P)_n}"'
    else
        [[ "$(declare -p "$_n" 2>/dev/null)" =~ ^declare\ -[aA] ]] || return 1
        local -n _ref="$_n"
        printf '%s\n' "${_ref[@]}"
    fi
}

# Files under <dir> that define shell function <name>, sorted.
_ssot_func_files() {
    local _fn="${1:-}" _dir="${2:-}"
    [[ -n "$_fn" && -d "$_dir" ]] || return 1
    \grep -rlE \
        --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=.cache --exclude-dir=backups \
        --include='*.sh' --include='*.bash' --include='*.zsh' \
        --include='.bash*' --include='.*.sh' --include='.*.zsh' \
        "(^[[:space:]]*function[[:space:]]+${_fn}([[:space:](]|\$)|^[[:space:]]*${_fn}[[:space:]]*\(\))" \
        "$_dir" 2>/dev/null | LC_ALL=C sort
}

# ==========================================
# 1. นิยามฟังก์ชัน _check() (เวอร์ชัน Cross-Shell)
# ==========================================
# Cache for lazy-sourcing in _check()
if [[ -z "${_SSOT_SOURCED_FILES_INIT:-}" ]]; then
    if [ -n "${ZSH_VERSION:-}" ]; then
        typeset -gA _SSOT_SOURCED_FILES 2>/dev/null || true
    else
        declare -gA _SSOT_SOURCED_FILES 2>/dev/null || true
    fi
    _SSOT_SOURCED_FILES_INIT=1
fi

_check() {
    local type="${1:--f}"
    local tar_input="${2:-}"
    local cmd="${3:-source}"
    local item=""
    [ $# -ge 3 ] && shift 3 || shift $#

    _check_exec() {
        local _t="$1"
        shift
        if [[ "$cmd" == "source" || "$cmd" == "." ]]; then
            if [[ -n "${_SSOT_SOURCED_FILES[$_t]:-}" ]]; then
                return 0
            fi
            if test "$type" "$_t"; then
                "$cmd" "$_t" "$@"
                local _rc=$?
                [[ $_rc -eq 0 ]] && _SSOT_SOURCED_FILES["$_t"]=1
                return $_rc
            fi
            return 1
        fi
        test "$type" "$_t" && "$cmd" "$_t" "$@"
    }

    local _items=""
    if _items="$(_ssot_array_items "$tar_input")"; then
        while IFS= read -r item; do
            [[ -n "$item" ]] && _check_exec "$item" "$@"
        done <<< "$_items"
        return 0
    fi

    _check_exec "$tar_input" "$@"
}
#-- helper for  functin, alias unbinding
unbinding(){
    local mode="" target="" want_a=0 want_f=0 single=0 removed=0
    while [[ "${1:-}" == -* ]]; do
        case "$1" in
            -a|-f|-af) mode="${1#-}"; shift ;;
            *) break ;;
        esac
    done
    target="${1:-}"
    [ -z "$target" ] && return 0

    case "$mode" in
        a)  want_a=1 ;;
        f)  want_f=1 ;;
        af) want_a=1; want_f=1 ;;
        *)  want_a=1; want_f=1; single=1 ;;   # default: remove the first match only
    esac

    # ตรวจ binding type ตาม shell ที่กำลังรันจริง (แม่นยำกว่าดูจาก JOE_ENV)
    local kind=""
    if [[ -n "${ZSH_VERSION:-}" ]]; then
        kind=$(whence -w "$target" 2>/dev/null | cut -d" " -f2)
    else
        kind=$(type -t "$target" 2>/dev/null)
    fi

    if (( want_a )) && [[ "$kind" == "alias" ]]; then
        unalias "$target" 2>/dev/null && removed=1
        if (( removed )); then c 45 b "done unalias"; cn 10 b "  $target"; fi
    fi
    if (( want_f )) && { (( ! single )) || (( ! removed )); } && [[ "$kind" == "function" ]]; then
        unset -f "$target" 2>/dev/null && removed=1
        if (( removed )); then c 45 b "done unfunction"; cn 10 b "  $target"; fi
    fi
    if (( removed )); then return 0; fi

    case "$mode" in
        a) cn 190 b "⚠ '$target' has no alias" ;;
        f) cn 190 b "⚠ '$target' has no function" ;;
        *) c 198 b "⚠ '$target' is not an alias/function" ;;
    esac
    return 1
}
#-- helper for source in subforder
guard() {
    local target
    local loaded_count=0

    for target in "$@"; do
        # 1. ถ้าเป็นโฟลเดอร์ ให้ค้นหาไฟล์ *.sh ในโฟลเดอร์ย่อยทั้งหมด (Recursive)
        if [ -d "$target" ]; then
            while IFS= read -r file; do
                if [ -f "$file" ]; then
                    source "$file"
                    ((loaded_count++))
                fi
            done < <(find "$target" -type f -name "*.sh" 2>/dev/null | sort)

        # 2. ถ้าเป็นไฟล์ธรรมดา ให้ source ได้เลย
        elif [ -f "$target" ]; then
            source "$target"
            ((loaded_count++))
        fi
    done

    # 3. ถ้าหาไฟล์ไม่เจอเลยทั้งในโฟลเดอร์และไฟล์ที่ระบุ ให้แจ้งเตือน
    if [ "$loaded_count" -eq 0 ]; then
        cn 214 b "[WARNING] No valid .sh files found to source from: $*" >&2
        return 1
    fi
}
# -- shell switch
# Sets the LOGIN shell permanently (passwd entry) AND swaps the running
# session. Use `sws b|bash|z|zsh`, or `sws` with no arg to toggle.
#
# BUG FIXED 2026-10-03: this used to switch only the current session
# because the chsh call silently failed:
#   * `chsh -s ...`       -> "PAM: Authentication failure" (no TTY/password)
#   * `sudo chsh -s ...`  -> exits 0 but writes NOTHING to /etc/passwd,
#                            so the change evaporated on the next login
# Verified on WSL: after `sudo chsh -s /usr/bin/bash`, passwd still said
# /usr/bin/zsh. `usermod -s` writes correctly and persists.
sws(){
    local shell_type="${1:-}"

    # ── Resolve the target shell to an ABSOLUTE path ─────────────
    # Termux's chsh rejects relative paths (".../usr/bin//bin/bash").
    _sws_find_shell(){
        local sh="${1:-}" p
        [[ -z "$sh" ]] && return 1
        p="$(command -v "$sh" 2>/dev/null)"
        if [[ -z "$p" || ! -x "$p" ]]; then
            cn red b "shell not found: $sh"
            return 1
        fi
        printf '%s' "$p"
    }

    # ── Read the shell currently recorded as the DEFAULT ─────────
    # Termux keeps no passwd login shell: `chsh` is a shell script that
    # symlinks $HOME/.termux/shell -> $PREFIX/bin/<shell>. Elsewhere the
    # default lives in the passwd entry. Check Termux first so we never
    # report a Linux passwd shell on Android.
    _sws_current_login_shell(){
        local u="${USER:-$(id -un)}" line
        if [[ "$JOE_ENV" == "TERMUX" || "$JOE_ENV" == "MUMU" || "$JOE_ENV" == "OPPO" || "$JOE_ENV" == "ACODEX" ]]; then
            [[ -L "$HOME/.termux/shell" ]] && readlink -f "$HOME/.termux/shell"
            return 0
        fi
        if command -v getent >/dev/null 2>&1; then
            line="$(getent passwd "$u" 2>/dev/null)"
        elif [[ -r /etc/passwd ]]; then
            line="$(grep "^${u}:" /etc/passwd 2>/dev/null | head -1)"
        fi
        [[ -n "$line" ]] && printf '%s' "${line##*:}"
    }

    _sws_is_termux(){
        [[ "$JOE_ENV" == "TERMUX" || "$JOE_ENV" == "MUMU" \
           || "$JOE_ENV" == "OPPO" || "$JOE_ENV" == "ACODEX" ]]
    }

    # ── Persist the login shell ──────────────────────────────────
    # Order matters: usermod first (works on WSL/Linux, silent no-op risk
    # with chsh), then chsh as the Termux/Android path.
    _sws_set_login_shell(){
        local abs_path="$1" before after
        before="$(_sws_current_login_shell)"

        if _sws_is_termux; then
            # Termux chsh prepends $PREFIX/bin to whatever it is given, so
            # an absolute path becomes ".../bin//data/.../bin/zsh" and it
            # refuses. Pass the bare name.
            chsh -s "$(basename "$abs_path")" 2>/dev/null
        else
            if command -v usermod >/dev/null 2>&1; then
                local -a _elev=()
                # WSL/GIT-BASH need root; native Linux userland does not.
                if [[ "$JOE_ENV" == "WSL" || "$JOE_ENV" == "WSL2" || "$JOE_ENV" == "GIT-BASH" || "$JOE_ENV" == "MSYS2" ]]; then
                    command -v sudo >/dev/null 2>&1 && _elev=(sudo)
                fi
                "${_elev[@]}" usermod -s "$abs_path" "$(id -un)" 2>/dev/null
            fi
            # Verify + fall back to chsh for boxes without usermod.
            after="$(_sws_current_login_shell)"
            if [[ "$after" != "$abs_path" ]] && command -v chsh >/dev/null 2>&1; then
                chsh -s "$abs_path" 2>/dev/null
                after="$(_sws_current_login_shell)"
            fi
        fi
        after="$(_sws_current_login_shell)"

        # ── VERIFY: never claim success on a silent failure ───────
        if [[ "$after" == "$abs_path" ]]; then
            cn 10 b "default shell -> ${abs_path}"
        else
            cn 196 b "could NOT change default shell (still: ${after:-unknown})"
            cn 244 d "   chsh/usermod failed — this session will still switch"
            return 1
        fi
    }

    # ── Switch this session too ─────────────────────────────────
    _sws_switch_session(){
        local abs_path="$1"
        export _SHELL="$(basename "$abs_path")"
        export SHELL="$abs_path"
        cn 226 b "↳ reloading session now..."
        exec "$abs_path" -l
    }

    # ── No-arg: interactive toggle ──────────────────────────────
    if [[ "$#" -eq 0 ]]; then
        local cur="${_SHELL:-${SHELL##*/}}"
        c 198 b "SHELL : "
        cn ora b "$cur"
        local target confirm _sws_prompt
        if [[ "$cur" == "bash" ]]; then
            _sws_prompt="SWITCH TO ZSH  (y/n): "
            target="zsh"
        elif [[ "$cur" == "zsh" ]]; then
            _sws_prompt="SWITCH TO BASH (y/n): "
            target="bash"
        else
            cn red b "Unknown shell: $cur"
            return 1
        fi
        # NOTE (portable): `read -p` is bash-only, and
        # `read "var?prompt" var` (with trailing var) swallows the
        # answer in zsh (same-name vars: first word goes to var 1,
        # the empty remainder overwrites var 2). printf + plain
        # `read -r` works identically in bash and zsh.
        printf '%s' "$(_ep "$_sws_prompt")" >&2
        read -r confirm
        [[ "$confirm" =~ ^[Yy]$ ]] || return 0
        local abs
        abs="$(_sws_find_shell "$target")" || return 1
        _sws_set_login_shell "$abs" || return 1
        _sws_switch_session "$abs"
        return
    fi

    # ── Direct arg: sws b / sws z ──────────────────────────────
    local target_shell
    case "$shell_type" in
        b|bash) target_shell="bash" ;;
        z|zsh)  target_shell="zsh"  ;;
        *)      cn red b "Usage: sws [b|bash|z|zsh]"; return 1 ;;
    esac

    local abs_path
    abs_path="$(_sws_find_shell "$target_shell")" || return 1
    _sws_set_login_shell "$abs_path" || return 1
    _sws_switch_session "$abs_path"
}
# -- shell detection
cshell() {
    # detection is canonical in checker.sh `_check_shell` (reads the RUNNING shell;
    # $_SHELL reports the login shell and lied after `sws`)
    local active_shell=""
    if typeset -f _check_shell >/dev/null 2>&1; then
        active_shell="$(_check_shell)"
    else
        active_shell="${ZSH_VERSION:+zsh}"
        [[ -n "$active_shell" ]] || active_shell="${BASH_VERSION:+bash}"
        active_shell="${active_shell:-${_SHELL:-bash}}"
    fi

    if [[ "$#" -eq 0 ]]; then
        cn ora b "$active_shell"
        return 0
    fi

    local mode="${1:-}"
    local zsh_cmd="${2:-}"
    local bash_cmd="${3:-}"

    case "$mode" in
        -d|--detect)
            if [[ "$active_shell" == "zsh" ]]; then
                eval "$zsh_cmd"
            else    
                eval "$bash_cmd"
            fi
            ;;
    esac
}

# ============================================================
# _check_JOE_ENV() — SSOT Canonical Environment Detector
# ============================================================
# Usage:
#   _check_JOE_ENV            → echo detected JOE_ENV (stdout)
#   _check_JOE_ENV --set      → detect + export JOE_ENV (only if not set)
#   _check_JOE_ENV --force    → detect + export JOE_ENV (always overwrite)
#
# Detection order (CRITICAL — do NOT reorder):
#   1. Termux / MuMu  (/data/data/com.termux exists)
#   2. ACODEX         (apk) ← MUST be before WSL check
#   3. WSL            (/proc/version contains "microsoft")
#   4. MSYS2 / GIT-BASH ($MSYSTEM / $OSTYPE=msys)
#   5. UNKNOWN
#
# NOTE: ACODEX runs on WSL filesystem → /proc/version has "microsoft"
#       → apk check must come first to avoid false WSL detection
# ============================================================
_check_JOE_ENV() {
    local _mode="${1:-}"   # --set | --force | (empty = just echo)
    local _result=""

    # Respect existing $JOE_ENV unless --force
    if [[ "$_mode" != "--force" && -n "${JOE_ENV:-}" ]]; then
        [[ "$_mode" == "--set" ]] && export JOE_ENV="${JOE_ENV}"
        echo "$JOE_ENV"
        return 0
    fi

    # Auto-detect
    if [[ -d "/data/data/com.termux" ]]; then
        local _model _brand _hardware _display
        _model="$(getprop ro.product.model 2>/dev/null)"
        _brand="$(getprop ro.product.brand 2>/dev/null)"
        _hardware="$(getprop ro.hardware 2>/dev/null)"
        _display="$(getprop ro.build.display.id 2>/dev/null)"
        if echo "$_model $_brand $_display" | grep -qiE '(MuMu|vphone)'; then
            _result="MUMU"
        elif echo "$_hardware" | grep -qiE '(goldfish|ranchu)'; then
            _result="MUMU"
        else
            _result="TERMUX"
        fi
    elif command -v apk >/dev/null 2>&1; then
        _result="ACODEX"
    elif grep -qi microsoft /proc/version 2>/dev/null; then
        if [[ "$(id -un 2>/dev/null)" == "joez" ]]; then
            _result="WSL2"
        else
            _result="WSL"
        fi
    elif [[ -n "${MSYSTEM:-}" ]] || [[ "${OSTYPE:-}" == "msys" ]] || [[ "$(uname -s 2>/dev/null)" =~ ^(MINGW|MSYS|CYGWIN) ]]; then
        if [[ -x /usr/bin/pacman || -f /etc/pacman.conf ]]; then
            _result="MSYS2"
        else
            _result="GIT-BASH"
        fi
    elif command -v apt >/dev/null 2>&1; then
        _result="USERLAND"
    else
        _result="UNKNOWN"
    fi

    # Export if requested
    if [[ "$_mode" == "--set" || "$_mode" == "--force" ]]; then
        export JOE_ENV="$_result"
    fi

    echo "$_result"
}
# ==========================================
# Main Functions
# ==========================================

# find_unsource_func — ค้นหาไฟล์ที่มี function นั้น
# รองรับ: single result (return path) / multi result (interactive picker)
# Usage: find_unsource_func <func_name> [search_dir] [--exclude <file>]... [--first]
#        find_unsource_func [--exclude <file>]... [--first] <func_name> [search_dir]

find_unsource_func() {
    local func_name=""
    local search_dir=""
    local auto_pick=0
    local -a excludes=()

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -f|--first|--auto)
                auto_pick=1
                shift
                ;;
            -e|--exclude|--skip)
                if [[ -z "${2:-}" ]]; then
                    echo "Error: $1 requires a file path" >&2
                    return 1
                fi
                excludes+=("$2")
                shift 2
                ;;
            --exclude=*|--skip=*)
                excludes+=("${1#*=}")
                shift
                ;;
            --)
                shift
                break
                ;;
            *)
                if [[ -z "$func_name" ]]; then
                    func_name="$1"
                elif [[ -z "$search_dir" ]]; then
                    search_dir="$1"
                fi
                shift
                ;;
        esac
    done

    while [[ $# -gt 0 ]]; do
        if [[ -z "$func_name" ]]; then
            func_name="$1"
        elif [[ -z "$search_dir" ]]; then
            search_dir="$1"
        fi
        shift
    done

    search_dir="${search_dir:-${SSOT:-${repository:-$HOME}}}"

    if [ -z "$func_name" ]; then
        echo "Usage: find_unsource_func <function_name> [directory] [--exclude <file>]..." >&2
        return 1
    fi

    if [ ! -d "$search_dir" ]; then
        echo "Search directory not found: $search_dir" >&2
        return 1
    fi

    local -a norm_excludes=()
    if (( ${#excludes[@]} > 0 )); then
        local _ex _ex_abs
        for _ex in "${excludes[@]}"; do
            [[ -z "$_ex" ]] && continue
            norm_excludes+=("$_ex")
            _ex_abs="$(realpath "$_ex" 2>/dev/null || readlink -f "$_ex" 2>/dev/null || true)"
            [[ -n "$_ex_abs" && "$_ex_abs" != "$_ex" ]] && norm_excludes+=("$_ex_abs")
        done
    fi

    _vlog "🔍 Searching for function '$func_name' in '$search_dir'..."

    # shared scanner (word-boundary match; skips .git/node_modules/.cache/backups)
    local -a matches=()
    local _hit _hit_abs _skip _ex_item
    while IFS= read -r _hit; do
        [[ -n "$_hit" ]] || continue
        _skip=0
        if (( ${#norm_excludes[@]} > 0 )); then
            for _ex_item in "${norm_excludes[@]}"; do
                if [[ "$_hit" == "$_ex_item" ]]; then
                    _skip=1
                    break
                fi
            done
            if (( ! _skip )); then
                _hit_abs="$(realpath "$_hit" 2>/dev/null || readlink -f "$_hit" 2>/dev/null || true)"
                if [[ -n "$_hit_abs" ]]; then
                    for _ex_item in "${norm_excludes[@]}"; do
                        if [[ "$_hit_abs" == "$_ex_item" ]]; then
                            _skip=1
                            break
                        fi
                    done
                fi
            fi
        fi
        (( _skip )) && continue
        matches+=("$_hit")
    done < <(_ssot_func_files "$func_name" "$search_dir")

    case "${#matches[@]}" in
        0)
            _vlog "❌ Function '$func_name' not found in '$search_dir'"
            return 1
            ;;
        1)
            echo "${matches[1]:-${matches[0]}}"
            ;;
        *)
            _vlog "🔀 Found ${#matches[@]} files containing '$func_name':"
            if (( auto_pick )); then
                local _first
                if [[ -n "${ZSH_VERSION:-}" ]]; then
                    _first="${matches[1]}"
                else
                    _first="${matches[0]}"
                fi
                _vlog "⚡ Auto-selecting first match: $_first"
                echo "$_first"
                return 0
            fi
            if command -v fzf >/dev/null 2>&1; then
                local selected
                selected=$(printf '%s\n' "${matches[@]}" | \
                    fzf --prompt="Source which file? > " \
                        --height=40% \
                        --border \
                        --preview="grep -n $func_name {}" \
                        --preview-window=down:5)
                [[ -n "$selected" ]] && echo "$selected" || return 1
            else
                # select needs a tty — a script must fail instead of hanging
                [[ -t 0 ]] || return 1
                local choice
                select choice in "${matches[@]}" "Cancel"; do
                    [[ "$choice" == "Cancel" || -z "$choice" ]] && return 1
                    echo "$choice"
                    return 0
                done
            fi
            ;;
    esac
}
alias fus='find_unsource_func'
auto_source() {
    local func=""
    local search_dir=""
    local -a exclude_args=()

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -e|--exclude|--skip)
                if [[ -z "${2:-}" ]]; then
                    echo "Error: $1 requires a file path" >&2
                    return 1
                fi
                exclude_args+=(--exclude "$2")
                shift 2
                ;;
            --exclude=*|--skip=*)
                exclude_args+=(--exclude "${1#*=}")
                shift
                ;;
            --)
                shift
                break
                ;;
            *)
                if [[ -z "$func" ]]; then
                    func="$1"
                elif [[ -z "$search_dir" ]]; then
                    search_dir="$1"
                fi
                shift
                ;;
        esac
    done

    while [[ $# -gt 0 ]]; do
        if [[ -z "$func" ]]; then
            func="$1"
        elif [[ -z "$search_dir" ]]; then
            search_dir="$1"
        fi
        shift
    done

    [[ -n "$func" ]] || {
        echo "Error: Please provide function name" >&2
        return 1
    }

    # ตรวจสอบว่าฟังก์ชันถูกโหลดไว้แล้วหรือยัง (รองรับทั้ง Bash/Zsh)
    _is_func_loaded "$func" && return 0

    local script_path
    script_path="$(find_unsource_func --first "$func" "${search_dir:-${SSOT:-$repository}}" "${exclude_args[@]}")" || return 1

    [[ -n "$script_path" ]] || {
        echo "Error: Function '$func' not found" >&2
        return 1
    }

    # สั่ง source ไฟล์สคริปต์ที่เจอ
    if source "$script_path"; then
        _vlog "✅ Sourced (${CURRENT_SHELL:-${_SHELL:-unknown}}): $script_path"
    else
        echo "❌ Failed to source: $script_path" >&2
        return 1
    fi
}
alias ausf='auto_source'

# ==========================================
# _guard_func — Error guard สำหรับใช้ใน scripts
# ตรวจสอบว่า function พร้อมใช้ก่อนเรียก — ถ้ายังไม่โหลดให้ auto-load
# Usage: _guard_func <func_name> [search_dir] && <func_name> "$@"
# Examples:
#   _guard_func "fm_cp" && fm_cp "$src" "$dst"
#   _guard_func "my_func" || exit 1
# ==========================================
_check_func() {
    local -a _funcs=()
    local context=""
    local item

    # detect context directory if passed as last argument (zsh-safe: no ${!#})
    if [[ $# -ge 2 && -d "${@: -1}" ]]; then
        local _last="${@: -1}"
        if ! _ssot_array_items "$_last" >/dev/null && ! _is_func_loaded "$_last"; then
            context="$_last"
            set -- "${@:1:$(( $# - 1 ))}"
        fi
    fi
    context="${context:-${SSOT:-${repository:-$HOME/projects/ssot}}}"

    local _items
    for item in "$@"; do
        [[ -z "$item" ]] && continue
        if _items="$(_ssot_array_items "$item")"; then
            _funcs+=($_items)
            continue
        fi
        _funcs+=("$item")
    done

    if [[ ${#_funcs[@]} -eq 0 ]]; then
        echo "❌ _check_func: No function name provided" >&2
        return 1
    fi

    local f err=0
    for f in "${_funcs[@]}"; do
        [[ -z "$f" ]] && continue
        if _is_func_loaded "$f"; then
            continue
        fi
        _vlog "⚠️  '$f' not loaded — attempting auto_source..."
        auto_source "$f" "$context" || {
            echo "❌ Cannot proceed: '$f' unavailable" >&2
            err=1
        }
    done
    return $err
}
if [[ -f "${SSOT:-$HOME/projects/ssot}/core/runtime/checker.sh" ]]; then
    _check -f "${SSOT:-$HOME/projects/ssot}/core/runtime/checker.sh"
fi
if [[ -f "${SSOT:-$HOME/projects/ssot}/core/runtime/lazy_load.sh" ]]; then
    _check -f "${SSOT:-$HOME/projects/ssot}/core/runtime/lazy_load.sh"
fi

