#!/usr/bin/env bash
# ============================================================
# projects-migrate.sh — ย้าย git repo จาก $HOME/<repo> ไป $PROJECTS_DIR/<repo>
# แล้วสร้าง junction/symlink ที่ path เดิมเพื่อ backward compatibility
# ============================================================
# Usage:
#   projects-migrate.sh --list            # ดูว่ามีอะไรจะย้าย
#   projects-migrate.sh --dry-run         # ดูคำสั่ง ไม่ลงมือ
#   projects-migrate.sh                   # ย้ายทั้งหมดที่เจอ
#   projects-migrate.sh <name> [<name>]   # ย้ายเฉพาะที่ระบุ
# ============================================================
# Dependencies: PROJECTS_DIR (core/00-env.sh) หรือ fallback $HOME/projects
# ============================================================

set -uo pipefail

PROJECTS_DIR="${PROJECTS_DIR:-$HOME/projects}"
HOME_REAL="${HOME}"

DRY_RUN=0
LIST_ONLY=0
TARGETS=()

for arg in "$@"; do
    case "$arg" in
        --dry-run|-n) DRY_RUN=1 ;;
        --list|-l)    LIST_ONLY=1 ;;
        -h|--help)    sed -n '2,14p' "$0"; exit 0 ;;
        -*)           echo "unknown option: $arg" >&2; exit 2 ;;
        *)            TARGETS+=("$arg") ;;
    esac
done

_C='\033[0;36m'; _G='\033[0;32m'; _Y='\033[1;33m'; _R='\033[0;31m'; _N='\033[0m'
log()  { printf "${_C}[migrate]${_N} %s\n" "$*"; }
ok()   { printf "${_G}  ok${_N} %s\n" "$*"; }
warn() { printf "${_Y}  !${_N} %s\n" "$*" >&2; }
err()  { printf "${_R}  x${_N} %s\n" "$*" >&2; }

is_windows() {
    case "${OSTYPE:-}" in msys*|cygwin*|win32*) return 0 ;; esac
    [[ -n "${MSYSTEM:-}" ]] && return 0
    return 1
}

is_link() {
    # junction บน Windows ถูกมองเป็น symlink โดย MSYS เหมือนกัน
    [[ -L "$1" ]] && return 0
    return 1
}

# หา repo ที่ยังอยู่ที่ $HOME โดยตรง
discover() {
    local d name
    for d in "$HOME_REAL"/*/; do
        name="$(basename "$d")"
        [[ "$name" == "projects" ]] && continue
        is_link "${d%/}" && continue
        [[ -d "${d%/}/.git" ]] || continue
        printf '%s\n' "$name"
    done
}

move_repo() {
    local name="$1"
    local src="$HOME_REAL/$name"
    local dst="$PROJECTS_DIR/$name"

    if [[ ! -d "$src/.git" ]]; then
        warn "$name: ไม่ใช่ git repo ที่ $src — ข้าม"
        return 1
    fi
    if [[ -e "$dst" ]]; then
        err "$name: ปลายทางมีอยู่แล้ว ($dst) — ข้ามเพื่อกันข้อมูลทับ"
        return 1
    fi
    if is_link "$src"; then
        ok "$name: เป็น link อยู่แล้ว — ข้าม"
        return 0
    fi

    if [[ $DRY_RUN -eq 1 ]]; then
        log "[dry-run] จะย้าย $src -> $dst แล้วสร้าง link กลับ"
        return 0
    fi

    mkdir -p "$PROJECTS_DIR"

    # 1) ย้ายข้อมูล
    if is_windows; then
        local wsrc wdst
        wsrc="$(cygpath -w "$src")"
        wdst="$(cygpath -w "$dst")"
        if ! robocopy "$wsrc" "$wdst" /MOVE /E /R:1 /W:1 /NFL /NDL /NJH /NJS /NP >/dev/null 2>&1; then
            local rc=$?
            if [[ $rc -ge 8 ]]; then
                err "$name: robocopy ล้มเหลว (rc=$rc) — อาจมี process ล็อกไฟล์"
                err "  แก้: ปิด terminal/program ที่ cwd อยู่ใน $src แล้วรันใหม่"
                return 1
            fi
        fi
    else
        if ! mv "$src" "$dst"; then
            err "$name: mv ล้มเหลว — มี process ล็อกอยู่?"
            return 1
        fi
    fi

    # 2) สร้าง link กลับที่ path เดิม
    if is_windows; then
        cmd //c mklink /J "$(cygpath -w "$src")" "$(cygpath -w "$dst")" >/dev/null 2>&1 \
            || { err "$name: mklink /J ล้มเหลว"; return 1; }
    else
        ln -s "$dst" "$src" || { err "$name: ln -s ล้มเหลว"; return 1; }
    fi

    ok "$name -> $dst (link ที่ $src)"
    return 0
}

main() {
    local names=()
    if [[ ${#TARGETS[@]} -gt 0 ]]; then
        names=("${TARGETS[@]}")
    else
        mapfile -t names < <(discover)
    fi

    if [[ ${#names[@]} -eq 0 ]]; then
        ok "ไม่มี repo ค้างที่ \$HOME — ทุกตัวอยู่ใน \$PROJECTS_DIR แล้ว"
        return 0
    fi

    log "PROJECTS_DIR=$PROJECTS_DIR"
    for n in "${names[@]}"; do
        if [[ $LIST_ONLY -eq 1 ]]; then
            printf '  %s\n' "$n"
        else
            move_repo "$n"
        fi
    done
}

main
