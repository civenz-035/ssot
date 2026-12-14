#!/bin/bash
# ======================================================
# 🎨 JOE'S TERMINAL THEME & PROMPT (WSL Ubuntu Edition)
# ======================================================

# 1. Colors & escape helpers (PS1-safe: ทุก escape sequence ต้องหุ้มด้วย \[ ... \])
# รองรับ psc <color> [style] <text...> ตามมาตรฐาน SSOT Color Engine V3 (core/01-colors.sh)
if ! command -v psc >/dev/null 2>&1; then
    _color_src="${SSOT:-${SCRIPTS_PATH:-$HOME/projects/ssot}}/core/01-colors.sh"
    [[ -f "$_color_src" ]] && source "$_color_src" 2>/dev/null
fi

# Fallback escape helper กรณีรันแยกเดี่ยวและยังไม่ได้ source 01-colors.sh
if ! command -v psc >/dev/null 2>&1; then
    psc() {
        local c="${1:-}" s="${2:-}" t="${3:-}"
        local num="$c"
        case "$c" in
            r) num=196;; lr) num=203;; g) num=82;; lg) num=46;; y) num=226;;
            cr) num=51;; b) num=33;; ora) num=208;; gr) num=244;;
        esac
        local st=""
        [[ "$s" =~ b ]] && st+="\e[1m"
        [[ "$s" =~ d ]] && st+="\e[2m"
        printf '\[\e[38;5;%sm%b\]%s\[\e[0m\]' "$num" "$st" "$t"
    }
fi

if ! command -v cbg >/dev/null 2>&1; then
    cbg() {
        local is_ps=0
        if [[ "$1" =~ ^(-p|-ps|--ps)$ ]]; then
            is_ps=1; shift
        fi
        local bg_num="$1"; shift
        local str="$*"
        local esc
        esc=$(printf '\033')
        local bg_seq="${esc}[48;5;${bg_num}m"
        local reset="${esc}[0m"
        local reset_short="${esc}[m"
        local reset_bg="${esc}[49m"
        local pfx sfx
        if [[ $is_ps -eq 1 || "$str" == *'\]'* || "$str" == *'\['* ]]; then
            pfx="\[${bg_seq}\]"
            sfx="\[${reset_bg}\]"
        else
            pfx="${bg_seq}"
            sfx="${reset_bg}"
        fi
        local res="${str//"$reset"/"$reset$bg_seq"}"
        res="${res//"$reset_short"/"$reset_short$bg_seq"}"
        res="${res//"$reset_bg"/"$bg_seq"}"
        printf "%s%s%s" "$pfx" "$res" "$sfx"
    }
fi

# -- helper color
_gr() {
    psc 235 d "$@"
}
_lw() {
    psc 15 b "$@"
}

# ======================================================
# 2. THEME DEFAULTS & CONFIGURATION SYSTEM
# ======================================================
: "${THEME_DEF_BORDER_TOP:=${BOT_LINE:-$'\u2581'}}"
: "${THEME_DEF_BORDER_BOT:=${TOP_LINE:-$'\u2594'}}"
: "${THEME_DEF_BORDER_SEP:=|}"
: "${THEME_DEF_BORDER_COLOR:=random}"
: "${THEME_DEF_BORDER_STYLE:=b}"
: "${THEME_DEF_STATUS:=❤️ ICE  }"

# หมวดหมู่ 1: Environment Tag (env_tag)
: "${THEME_DEF_ENV:=${JOE_ENV:-${MY_DEVICE:-WSL2}}}"
: "${THEME_DEF_ENV_COLOR:=202}"
: "${THEME_DEF_ENV_STYLE:=d}"

# หมวดหมู่ 2: Current Shell (cur_shell)
: "${THEME_DEF_SHELL:=auto}"
: "${THEME_DEF_SHELL_COLOR:=240}"
: "${THEME_DEF_SHELL_STYLE:=d}"

# หมวดหมู่ 3: Current User (cur_user)
: "${THEME_DEF_USER:=auto}"
: "${THEME_DEF_USER_COLOR:=33}"
: "${THEME_DEF_USER_STYLE:=b}"

# หมวดหมู่ 4: Current Host (cur_host)
: "${THEME_DEF_HOST:=auto}"
: "${THEME_DEF_HOST_COLOR:=198}"
: "${THEME_DEF_HOST_STYLE:=d}"

# หมวดหมู่ 5: Current Directory (current_dir)
: "${THEME_DEF_DIR:=auto}"
: "${THEME_DEF_DIR_COLOR:=242}"
: "${THEME_DEF_DIR_STYLE:=d}"

# อื่นๆ
: "${THEME_DEF_POINTER:=-→}"
: "${THEME_DEF_CONTENT_BG:=16}"
: "${THEME_DEF_GIT:=1}"
: "${THEME_DEF_MINI:=1}"
: "${THEME_DEF_FETCH:=1}"

theme_default_config() {
    while (( $# > 0 )); do
        case "$1" in
            # --------------------------------------------------
            # หมวดหมู่ที่ 1: env_tag -> tdc -e <color> <style> <label>
            # --------------------------------------------------
            -e|--env|-env|--env-tag)
                [[ -n "${2:-}" && "$2" != "-" ]] && THEME_DEF_ENV_COLOR="$2"
                [[ -n "${3:-}" && "$3" != "-" ]] && THEME_DEF_ENV_STYLE="$3"
                if [[ -n "${4:-}" && "$4" != "-" ]]; then
                    if [[ "$4" == "auto" ]]; then
                        THEME_DEF_ENV="${JOE_ENV:-${MY_DEVICE:-WSL2}}"
                    else
                        THEME_DEF_ENV="$4"
                    fi
                fi
                shift $(( $# >= 4 ? 4 : $# )) ;;

            # --------------------------------------------------
            # หมวดหมู่ที่ 2: cur_shell -> tdc -sh <color> <style> <label>
            # --------------------------------------------------
            -sh|--shell|-shell|--cur-shell)
                [[ -n "${2:-}" && "$2" != "-" ]] && THEME_DEF_SHELL_COLOR="$2"
                [[ -n "${3:-}" && "$3" != "-" ]] && THEME_DEF_SHELL_STYLE="$3"
                if [[ -n "${4:-}" && "$4" != "-" ]]; then
                    THEME_DEF_SHELL="$4"
                fi
                shift $(( $# >= 4 ? 4 : $# )) ;;

            # --------------------------------------------------
            # หมวดหมู่ที่ 3: cur_user -> tdc -u <color> <style> <label>
            # --------------------------------------------------
            -u|--user|-user|--cur-user)
                [[ -n "${2:-}" && "$2" != "-" ]] && THEME_DEF_USER_COLOR="$2"
                [[ -n "${3:-}" && "$3" != "-" ]] && THEME_DEF_USER_STYLE="$3"
                if [[ -n "${4:-}" && "$4" != "-" ]]; then
                    THEME_DEF_USER="$4"
                fi
                shift $(( $# >= 4 ? 4 : $# )) ;;

            # --------------------------------------------------
            # หมวดหมู่ที่ 4: cur_host -> tdc -H <color> <style> <label>
            # --------------------------------------------------
            -H|-host|--host|--cur-host)
                [[ -n "${2:-}" && "$2" != "-" ]] && THEME_DEF_HOST_COLOR="$2"
                [[ -n "${3:-}" && "$3" != "-" ]] && THEME_DEF_HOST_STYLE="$3"
                if [[ -n "${4:-}" && "$4" != "-" ]]; then
                    THEME_DEF_HOST="$4"
                fi
                shift $(( $# >= 4 ? 4 : $# )) ;;

            # --------------------------------------------------
            # หมวดหมู่ที่ 5: current_dir -> tdc -d <color> <style> <label>
            # --------------------------------------------------
            -d|--dir|-dir|--current-dir)
                [[ -n "${2:-}" && "$2" != "-" ]] && THEME_DEF_DIR_COLOR="$2"
                [[ -n "${3:-}" && "$3" != "-" ]] && THEME_DEF_DIR_STYLE="$3"
                if [[ -n "${4:-}" && "$4" != "-" ]]; then
                    THEME_DEF_DIR="$4"
                fi
                shift $(( $# >= 4 ? 4 : $# )) ;;

            # --------------------------------------------------
            # Border & Layout
            # --------------------------------------------------
            -b|--border)
                local _val="${2:-}"
                if [[ "$_val" == *,* ]]; then
                    IFS=',' read -r _t _b _s _c <<< "$_val"
                    [[ -n "$_t" ]] && THEME_DEF_BORDER_TOP="$_t"
                    [[ -n "$_b" ]] && THEME_DEF_BORDER_BOT="$_b"
                    [[ -n "$_s" ]] && THEME_DEF_BORDER_SEP="$_s"
                    [[ -n "$_c" ]] && THEME_DEF_BORDER_COLOR="$_c"
                elif [[ -n "$_val" ]]; then
                    THEME_DEF_BORDER_TOP="$_val"
                    THEME_DEF_BORDER_BOT="$_val"
                fi
                shift 2 ;;
            -bc|--border-color)
                THEME_DEF_BORDER_COLOR="${2:-random}" ; shift 2 ;;
            -bs|--border-style)
                THEME_DEF_BORDER_STYLE="${2:-b}" ; shift 2 ;;
            -sep|--border-sep)
                THEME_DEF_BORDER_SEP="${2:-|}" ; shift 2 ;;
            -s|--status|--title|-t)
                THEME_DEF_STATUS="${2:-'(ﾉ◕ .7oEz ◕)ﾉ*:･ﾟ✧'}" ; shift 2 ;;
            -p|--pointer|--arrow)
                THEME_DEF_POINTER="${2:--→}" ; shift 2 ;;
            -bg|--bg-color|--content-bg)
                THEME_DEF_CONTENT_BG="${2:-16}" ; shift 2 ;;
            --no-bg)
                THEME_DEF_CONTENT_BG="none" ; shift ;;
            --git)
                THEME_DEF_GIT=1 ; shift ;;
            --no-git)
                THEME_DEF_GIT=0 ; shift ;;
            --mini)
                THEME_DEF_MINI=1 ; shift ;;
            --no-mini)
                THEME_DEF_MINI=0 ; shift ;;
            --fetch)
                THEME_DEF_FETCH=1 ; shift ;;
            --no-fetch)
                THEME_DEF_FETCH=0 ; shift ;;

            # Legacy fallback flags
            -ec|--env-color)
                THEME_DEF_ENV_COLOR="${2:-202}" ; shift 2 ;;
            -dc|--dir-color)
                THEME_DEF_DIR_COLOR="${2:-242}" ; shift 2 ;;
            -ds|--dir-style)
                THEME_DEF_DIR_STYLE="${2:-d}" ; shift 2 ;;

            -r|--reset)
                THEME_DEF_BORDER_TOP="${BOT_LINE:-$'\u2581'}"
                THEME_DEF_BORDER_BOT="${TOP_LINE:-$'\u2594'}"
                THEME_DEF_BORDER_SEP='|'
                THEME_DEF_BORDER_COLOR='random'
                THEME_DEF_BORDER_STYLE='b'
                THEME_DEF_STATUS='(ﾉ◕ .7oEz ◕)ﾉ*:･ﾟ✧'
                THEME_DEF_ENV="${JOE_ENV:-${MY_DEVICE:-WSL2}}"
                THEME_DEF_ENV_COLOR=202
                THEME_DEF_ENV_STYLE=d
                THEME_DEF_SHELL="auto"
                THEME_DEF_SHELL_COLOR=240
                THEME_DEF_SHELL_STYLE=d
                THEME_DEF_USER="auto"
                THEME_DEF_USER_COLOR=33
                THEME_DEF_USER_STYLE=b
                THEME_DEF_HOST="auto"
                THEME_DEF_HOST_COLOR=198
                THEME_DEF_HOST_STYLE=d
                THEME_DEF_DIR="auto"
                THEME_DEF_DIR_COLOR=242
                THEME_DEF_DIR_STYLE=d
                THEME_DEF_POINTER='-→'
                THEME_DEF_CONTENT_BG=16
                THEME_DEF_GIT=1
                THEME_DEF_MINI=1
                THEME_DEF_FETCH=1
                shift ;;
            -h|--help)
                cat <<'EOF'
Usage: tdc [OPTIONS] (or theme_default_config)

Category Configs (Format: <flag> <color> <style> <label> -> shift 4):
  -e,  --env   <col> <style> <label>   Environment tag (use '-' or 'auto' for default)
  -sh, --shell <col> <style> <label>   Current shell (use '-' or 'auto' for default)
  -u,  --user  <col> <style> <label>   Current user (use '-' or 'auto' for default)
  -H,  --host  <col> <style> <label>   Current host (use '-' or 'auto' for default)
  -d,  --dir   <col> <style> <label>   Current dir (use '-' or 'auto' for dynamic dir)

Border & Layout Options:
  -b,  --border <str|t,b,s,c>          Border char(s) (e.g. "━" or "━,━,|,92")
  -bc, --border-color <col>            Border color (256-color num or 'random')
  -bs, --border-style <style>          Border style (b=bold, d=dim)
  -sep,--border-sep <char>             Border separator (default '|')
  -s,  --status <text>                 Custom status/kaomoji text
  -p,  --pointer <symbol>              Prompt pointer symbol (default: -→)
  -bg, --bg-color <col>                Content background color (or 'none')
  --no-bg                              Disable content background
  --git / --no-git                     Toggle git branch in prompt
  --mini / --no-mini                   Toggle smart mini prompt mode
  --fetch / --no-fetch                 Toggle fastfetch on startup
  -r,  --reset                         Reset all theme settings to defaults
  -h,  --help                          Display this help message
EOF
                return 0 ;;
            *)
                shift ;;
        esac
    done
}

# Function สะดวกสำหรับปรับแต่งทันทีจาก Terminal (ห้ามตั้ง alias ชื่อเดียวกับฟังก์ชัน)
unalias tdc 2>/dev/null || true
tdc() { theme_default_config "$@"; }

# 3. ฟังก์ชันตรวจสอบ Git Branch แบบไม่หน่วงเครื่อง (Lightweight Git Status)
_git_prompt() {
    if (( THEME_DEF_GIT != 1 )); then
        return 0
    fi
    if command -v git >/dev/null 2>&1; then
        local branch
        branch=$(git branch --show-current 2>/dev/null)
        if [ -n "$branch" ]; then
            # Fast-path: On WSL /mnt/* (Windows NTFS mounts), skip slow porcelain disk walk
            if [[ "$PWD" == /mnt/* ]]; then
                psc 82 b " 🌿 ${branch}"
            elif [ -n "$(git status --porcelain -uno 2>/dev/null)" ]; then
                psc y b " 🌿 ${branch}*"
            else
                psc 82 b " 🌿 ${branch}"
            fi
        fi
    fi
}

# 4. ฟังก์ชันสร้างเส้นแบ่ง (Border line)
_draw_border() {
    local char="${1:-┈}"
    local count="${2:-40}"
    (( count < 1 )) && count=1
    printf '%.0s'"$char" $(seq 1 "$count")
}

# 5. ประกอบร่างเป็น Dynamic PS1 (Prompt) — BASH ONLY
if [[ -n "${BASH_VERSION:-}" ]]; then

_set_prompt() {
    local exit_code=$?
    local _cur_row=0

    # 1. อ่านตำแหน่ง Cursor ปัจจุบัน
    if [[ -t 0 ]] && [[ -t 1 ]]; then
        local _old_stty
        _old_stty=$(stty -g 2>/dev/null)
        stty -echo 2>/dev/null
        printf '\033[6n' >/dev/tty 2>/dev/null
        IFS='[;R' read -r -d 'R' _ _cur_row _ </dev/tty 2>/dev/null
        stty "$_old_stty" 2>/dev/null
    fi

    [[ "$_cur_row" =~ ^[0-9]+$ ]] || _cur_row=0

    local _prev_row=${_SSOT_LAST_ROW:-0}
    _SSOT_LAST_ROW=$_cur_row

    local _max_lines
    _max_lines=$(tput lines 2>/dev/null || echo "${LINES:-24}")

    # คำสั่งถูกรันจริงไหม (Enter เปล่า HISTCMD ไม่เพิ่ม)
    local _ran=0
    [[ "$HISTCMD" != "${_SSOT_LAST_HIST:-}" ]] && _ran=1
    _SSOT_LAST_HIST=$HISTCMD

    # _SSOT_USED = ระยะจากหัว full banner ถึง cursor ปัจจุบัน
    if (( _cur_row <= 1 || _cur_row < _prev_row )); then
        _SSOT_USED=$_max_lines            # clear / cursor กระโดดขึ้น -> บังคับ full
    else
        local _d
        if (( _cur_row < _max_lines )); then
            _d=$(( _cur_row - _prev_row ))            # ยังไม่ชนขอบ วัดตรง
        elif (( _prev_row < _max_lines )); then
            _d=$(( _max_lines - _prev_row ))          # เพิ่งชนขอบ
        else
            _d=1                                      # ติดขอบต่อเนื่อง (Enter 1 แถว)
        fi
        (( _cur_row >= _max_lines && _ran )) && _d=$(( _d + 1 ))  # เดา output ขั้นต่ำ 1 บรรทัด
        _SSOT_USED=$(( ${_SSOT_USED:-99999} + _d ))
    fi

    local show_mini=0
    if (( THEME_DEF_MINI == 1 && _SSOT_USED < _max_lines )); then
        show_mini=1
    else
        _SSOT_USED=3                      # full สูง 4 แถว หัวอยู่เหนือ cursor 3 แถว
    fi

    # ถ้าเข้าเงื่อนไข Mini Prompt: พิมพ์เฉพาะ pointer ย่อแล้วจบฟังก์ชันทันที
    if (( show_mini == 1 )); then
        if [ $exit_code -eq 0 ]; then
            PS1=" $(psc lg b "  ${THEME_DEF_POINTER}  ") "
        else
            PS1=" $(psc lr b "  ${THEME_DEF_POINTER}  ") "
        fi
        return
    fi

    local last_status_raw="$THEME_DEF_STATUS"
    local last_status
    if [ $exit_code -eq 0 ]; then
        last_status="$(psc 45 b "$last_status_raw")"
    else
        last_status="$(psc lr b "$last_status_raw")"
    fi

    # -- Environment / Current shell
    local cur_env="$THEME_DEF_ENV"
    [[ -z "$cur_env" || "$cur_env" == "auto" ]] && cur_env="${JOE_ENV:-${MY_DEVICE:-WSL2}}"

    local cur_shell="$THEME_DEF_SHELL"
    [[ -z "$cur_shell" || "$cur_shell" == "auto" ]] && cur_shell="${_SHELL:-${SHELL##*/}}"

    local env_tag="< $(psc "$THEME_DEF_ENV_COLOR" "$THEME_DEF_ENV_STYLE" "$cur_env") : $(psc "$THEME_DEF_SHELL_COLOR" "$THEME_DEF_SHELL_STYLE" "$cur_shell") >"

    # -- USER@HOST
    local cur_user="$THEME_DEF_USER"
    [[ -z "$cur_user" || "$cur_user" == "auto" ]] && cur_user="${USER:-$(id -un)}"

    local cur_host="$THEME_DEF_HOST"
    [[ -z "$cur_host" || "$cur_host" == "auto" ]] && cur_host="${NODE_HOST:-wsl2}"

    local user_host="$(psc "$THEME_DEF_USER_COLOR" "$THEME_DEF_USER_STYLE" "$cur_user")@$(psc "$THEME_DEF_HOST_COLOR" "$THEME_DEF_HOST_STYLE" "$cur_host")"

    # -- Current Dir & Git
    local cur_dir="$THEME_DEF_DIR"
    [[ -z "$cur_dir" || "$cur_dir" == "auto" ]] && cur_dir="${PWD/#$HOME/\~}"

    local current_dir="$(psc "$THEME_DEF_DIR_COLOR" "$THEME_DEF_DIR_STYLE" "$cur_dir")"
    local git_info="$(_git_prompt)"

    # --- ปิดแถวหัวท้ายทาสีเดียวกับขอบบนล่าง
    local c_box
    if [[ "$THEME_DEF_BORDER_COLOR" == "random" ]] && command -v random_core >/dev/null 2>&1; then
        c_box=$(random_core roll border "$RC_PALETTE_DIM")
    else
        c_box="${THEME_DEF_BORDER_COLOR:-240}"
        [[ "$c_box" =~ ^[0-9]+$ ]] || c_box=240
    fi
    local sep="$(psc "$c_box" "$THEME_DEF_BORDER_STYLE" "$THEME_DEF_BORDER_SEP")"

    # -- 1. รวมเนื้อหาของแถวกลางจริงที่จะแสดงผล
    local prompt_content="${sep} ${last_status} ${env_tag} ${user_host} in ${current_dir}${git_info} ${sep}"
    if command -v cbg >/dev/null 2>&1 && [[ -n "${THEME_DEF_CONTENT_BG:-}" && "${THEME_DEF_CONTENT_BG}" != "none" ]]; then
        prompt_content="$(cbg "$THEME_DEF_CONTENT_BG" "$prompt_content")"
    fi

    # -- 2. Dynamic border calculation: ยิงวัดความกว้างรอบเดียว (One-Shot)
    local term_w
    term_w=$(tput cols 2>/dev/null || echo "${COLUMNS:-80}")
    (( term_w < 37 )) && term_w=37

    local text_len
    if command -v _w >/dev/null 2>&1; then
        text_len=$(_w "$prompt_content")
    else
        text_len=${#prompt_content}
    fi

    local lens=$((text_len -1))
    (( lens > (term_w - 2) )) && lens=$(( term_w - 2 ))

    local _str_t="" _str_b=""
    for (( _i = 1; _i <= lens; _i++ )); do
        _str_t+="${THEME_DEF_BORDER_TOP}"
        _str_b+="${THEME_DEF_BORDER_BOT}"
    done

    local border_top="$(psc "$c_box" "$THEME_DEF_BORDER_STYLE" "${_str_t}")"
    local border_bot="$(psc "$c_box" "$THEME_DEF_BORDER_STYLE" "${_str_b}")"
    # -- 3. ประกอบร่าง Dynamic PS1 (Prompt)
    local PS1_=""
    PS1_+="${border_top}\n"
    PS1_+="${prompt_content}\n"
    PS1_+="${border_bot}\n"
    PS1_+=" ${THEME_DEF_POINTER} "

    export -n PS1 2>/dev/null || true
    PS1=$PS1_
}

_SSOT_LAST_ROW=0
_SSOT_USED=99999      # ค่าสูง = prompt แรกได้ full เสมอ
_SSOT_LAST_HIST=
export -n PROMPT_COMMAND 2>/dev/null || true
PROMPT_COMMAND=_set_prompt

elif [[ -n "${ZSH_VERSION:-}" ]]; then
    unset PROMPT_COMMAND
    export -n PROMPT_COMMAND 2>/dev/null || true
fi

# 6. Apply configuration from arguments if provided
if (( $# > 0 )); then
    theme_default_config "$@"
fi

# 7. Show Fastfetch (only in interactive WSL shells with logo)
if [[ $- == *i* ]] && command -v fastfetch >/dev/null 2>&1; then
    if [ "$JOE_ENV" = "WSL" ] && (( THEME_DEF_FETCH == 1 )); then
        fastfetch --logo ubuntu
    fi
fi
