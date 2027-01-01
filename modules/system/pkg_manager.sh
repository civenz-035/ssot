#!/usr/bin/env bash
# pkg_manager - ติดตั้ง package อัตโนมัติ ตรวจ environment และ package manager จริงให้เอง
#
# Usage:
#   pkg_manager [-c|--check-only] [-u|--update] [-h|--help] [--] <package_name> [binary_name] [overrides]
#
# Flags:
#   -c, --check-only   แค่เช็คว่าติดตั้งแล้วหรือยัง ไม่ลง ไม่มี side effect
#   -u, --update       อัปเดต package database/ระบบก่อนติดตั้ง
#   -h, --help         แสดงวิธีใช้งาน
#
# Arguments:
#   package_name       ชื่อ package ที่ใช้ default กับทุก package manager
#   binary_name        (optional) ชื่อ binary ที่รันจริง ถ้าไม่ตรงกับชื่อ package
#                      เช่น pkg_manager ripgrep rg
#   overrides          (optional) ชื่อ package เฉพาะ manager รูปแบบ "key=value,key=value"
#                      คีย์ที่รองรับ: apt, pacman, apk, termux, dnf, zypper, brew, winget
#                      เช่น pkg_manager micro micro "winget=zyedidia.Micro,apt=micro"
#
# Environment ($JOE_ENV): TERMUX, MUMU, OPPO, REDMI, WSL, WSL2, DICE-LAB, ACODEX, KALI,
#                         GIT-BASH, MSYS2, LINUX, MACOS  (+ autodetect fallback)

_pm_as_root() {
    if [[ "${EUID:-$(id -u 2>/dev/null || echo 1)}" -eq 0 ]]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        "$@"
    fi
}

_pm_detect_env() {
    local env="${JOE_ENV:-}"
    if [[ -n "$env" ]]; then
        printf '%s' "$env"
        return 0
    fi

    if [[ -n "${TERMUX_VERSION:-}" || "${PREFIX:-}" == *"com.termux"* ]]; then
        env="TERMUX"
    elif [[ -n "${MSYSTEM:-}" || "${OSTYPE:-}" == "msys"* || "${OSTYPE:-}" == "cygwin"* ]]; then
        env="GIT-BASH"
    elif [[ "${OSTYPE:-}" == "darwin"* ]]; then
        env="MACOS"
    elif grep -qi microsoft /proc/version 2>/dev/null; then
        env="WSL"
    elif command -v apk >/dev/null 2>&1; then
        env="ACODEX"
    else
        env="LINUX"
    fi
    printf '%s' "$env"
}

_pm_default_bin() {
    local pkg="$1"
    case "$pkg" in
        openssh|openssh-client|openssh-server) printf 'ssh' ;;
        ncurses-utils|ncurses-bin|ncurses)     printf 'tput' ;;
        ripgrep)                               printf 'rg' ;;
        fd-find)                               printf 'fd' ;;
        iproute2)                              printf 'ip' ;;
        *)                                     printf '%s' "$pkg" ;;
    esac
}

# Package name mapping: auto-detect correct name per package manager
# Format: _pm_alias_<canonical_name>="apt:name|pacman:name|apk:name|..."
_pm_alias() {
    local pkg="$1"
    local pm="$2"  # apt, pacman, apk, dnf, zypper, brew, winget, termux
    local alias
    
    case "$pkg" in
        # GitHub CLI
        gh)
            case "$pm" in
                pacman)  printf 'github-cli' ;;
                apt)     printf 'gh' ;;
                apk)     printf 'github-cli' ;;
                dnf)     printf 'gh' ;;
                zypper)  printf 'gh' ;;
                brew)    printf 'gh' ;;
                winget)  printf 'GitHub.cli' ;;
                termux)  printf 'gh' ;;
                *)       printf '%s' "$pkg" ;;
            esac
            ;;
        # fd (file finder)
        fd|fd-find)
            case "$pm" in
                apt)     printf 'fd-find' ;;
                pacman)  printf 'fd' ;;
                apk)     printf 'fd' ;;
                dnf)     printf 'fd-find' ;;
                zypper)  printf 'fd' ;;
                brew)    printf 'fd' ;;
                termux)  printf 'fd' ;;
                *)       printf 'fd' ;;
            esac
            ;;
        # ripgrep
        rg|ripgrep)
            case "$pm" in
                apt)     printf 'ripgrep' ;;
                pacman)  printf 'ripgrep' ;;
                apk)     printf 'ripgrep' ;;
                termux)  printf 'ripgrep' ;;
                *)       printf 'ripgrep' ;;
            esac
            ;;
        # bat (cat clone)
        bat)
            case "$pm" in
                apt)     printf 'bat' ;;
                pacman)  printf 'bat' ;;
                apk)     printf 'bat' ;;
                termux)  printf 'bat' ;;
                *)       printf 'bat' ;;
            esac
            ;;
        # exa/eza (ls alternative)
        exa|eza)
            case "$pm" in
                apt)     printf 'eza' ;;
                pacman)  printf 'eza' ;;
                apk)     printf 'eza' ;;
                termux)  printf 'eza' ;;
                brew)    printf 'eza' ;;
                *)       printf 'eza' ;;
            esac
            ;;
        # fzf (fuzzy finder)
        fzf)
            case "$pm" in
                apt)     printf 'fzf' ;;
                pacman)  printf 'fzf' ;;
                apk)     printf 'fzf' ;;
                termux)  printf 'fzf' ;;
                brew)    printf 'fzf' ;;
                *)       printf 'fzf' ;;
            esac
            ;;
        # jq (JSON processor)
        jq)
            case "$pm" in
                apt)     printf 'jq' ;;
                pacman)  printf 'jq' ;;
                apk)     printf 'jq' ;;
                termux)  printf 'jq' ;;
                brew)    printf 'jq' ;;
                *)       printf 'jq' ;;
            esac
            ;;
        # lazygit
        lazygit)
            case "$pm" in
                pacman)  printf 'lazygit' ;;
                apt)     printf 'lazygit' ;;
                apk)     printf 'lazygit' ;;
                termux)  printf 'lazygit' ;;
                brew)    printf 'lazygit' ;;
                *)       printf 'lazygit' ;;
            esac
            ;;
        # neovim
        nvim|neovim)
            case "$pm" in
                apt)     printf 'neovim' ;;
                pacman)  printf 'neovim' ;;
                apk)     printf 'neovim' ;;
                termux)  printf 'neovim' ;;
                brew)    printf 'neovim' ;;
                *)       printf 'neovim' ;;
            esac
            ;;
        # zoxide (smart cd)
        zoxide|zox)
            case "$pm" in
                apt)     printf 'zoxide' ;;
                pacman)  printf 'zoxide' ;;
                apk)     printf 'zoxide' ;;
                termux)  printf 'zoxide' ;;
                brew)    printf 'zoxide' ;;
                *)       printf 'zoxide' ;;
            esac
            ;;
        # starship (prompt)
        starship)
            case "$pm" in
                pacman)  printf 'starship' ;;
                apt)     printf 'starship' ;;
                apk)     printf 'starship' ;;
                termux)  printf 'starship' ;;
                brew)    printf 'starship' ;;
                *)       printf 'starship' ;;
            esac
            ;;
        # delta (git diff)
        delta|git-delta)
            case "$pm" in
                pacman)  printf 'git-delta' ;;
                apt)     printf 'git-delta' ;;
                termux)  printf 'git-delta' ;;
                brew)    printf 'git-delta' ;;
                *)       printf 'git-delta' ;;
            esac
            ;;
        # Default: return original package name
        *)
            printf '%s' "$pkg"
            ;;
    esac
}

_pm_install_unix() {
    local do_update="$1"
    local apt_pkg="$2"
    local pacman_pkg="$3"
    local apk_pkg="$4"
    local dnf_pkg="$5"
    local zypper_pkg="$6"
    local brew_pkg="$7"

    if command -v pacman >/dev/null 2>&1; then
        echo "[pkg_manager] ใช้ pacman ติดตั้ง '$pacman_pkg'"
        if [[ "$do_update" -eq 1 ]]; then
            _pm_as_root pacman -Syu --needed --noconfirm "$pacman_pkg"
        else
            # Arch best practice: avoid partial upgrade; sync+upgrade only if DB is empty or install fails
            _pm_as_root pacman -S --needed --noconfirm "$pacman_pkg" || \
                _pm_as_root pacman -Syu --needed --noconfirm "$pacman_pkg"
        fi
    elif command -v apt-get >/dev/null 2>&1; then
        echo "[pkg_manager] ใช้ apt-get ติดตั้ง '$apt_pkg'"
        if [[ "$do_update" -eq 1 ]]; then
            _pm_as_root apt-get update && _pm_as_root apt-get upgrade -y && _pm_as_root apt-get install -y "$apt_pkg"
        else
            _pm_as_root apt-get update && _pm_as_root apt-get install -y "$apt_pkg"
        fi
    elif command -v apk >/dev/null 2>&1; then
        echo "[pkg_manager] ใช้ apk ติดตั้ง '$apk_pkg'"
        if [[ "$do_update" -eq 1 ]]; then
            _pm_as_root apk update && _pm_as_root apk upgrade && _pm_as_root apk add "$apk_pkg"
        else
            _pm_as_root apk update && _pm_as_root apk add "$apk_pkg"
        fi
    elif command -v dnf >/dev/null 2>&1; then
        echo "[pkg_manager] ใช้ dnf ติดตั้ง '$dnf_pkg'"
        if [[ "$do_update" -eq 1 ]]; then
            _pm_as_root dnf upgrade -y && _pm_as_root dnf install -y "$dnf_pkg"
        else
            _pm_as_root dnf install -y "$dnf_pkg"
        fi
    elif command -v zypper >/dev/null 2>&1; then
        echo "[pkg_manager] ใช้ zypper ติดตั้ง '$zypper_pkg'"
        if [[ "$do_update" -eq 1 ]]; then
            _pm_as_root zypper --non-interactive refresh && _pm_as_root zypper --non-interactive install "$zypper_pkg"
        else
            _pm_as_root zypper --non-interactive install "$zypper_pkg"
        fi
    elif command -v brew >/dev/null 2>&1; then
        echo "[pkg_manager] ใช้ brew ติดตั้ง '$brew_pkg'"
        if [[ "$do_update" -eq 1 ]]; then
            brew update && brew install "$brew_pkg"
        else
            brew install "$brew_pkg"
        fi
    else
        echo "[pkg_manager] ไม่พบ package manager ที่รองรับ (pacman/apt-get/apk/dnf/zypper/brew)" >&2
        return 1
    fi
}

pkg_manager() {
    local check_only=0
    local do_update=0

    # ---- parse leading flags ----
    while [[ $# -gt 0 && "$1" == -* ]]; do
        case "$1" in
            -c|--check-only) check_only=1; shift ;;
            -u|--update)     do_update=1; shift ;;
            -h|--help)
                cat <<'EOF'
Usage: pkg_manager [-c|--check-only] [-u|--update] [-h|--help] [--] <package_name> [binary_name] [overrides]

  -c, --check-only   Check only; do not install
  -u, --update       Update package index/system before installing
  -h, --help         Show this help message

Overrides format: "key=value,key=value"
Supported keys: apt, pacman, apk, termux, dnf, zypper, brew, winget
EOF
                return 0
                ;;
            --) shift; break ;;
            *)
                echo "[pkg_manager] ไม่รู้จัก flag '$1'" >&2
                return 1
                ;;
        esac
    done

    local pkg="${1:-}"
    local bin="${2:-}"
    local overrides="${3:-}"

    if [[ -z "$pkg" ]]; then
        echo "Usage: pkg_manager [-c|--check-only] [-u|--update] <package_name> [binary_name] [overrides]" >&2
        return 1
    fi

    [[ -z "$bin" ]] && bin="$(_pm_default_bin "$pkg")"

    # ---- parse overrides "key=value,key=value" (bash + zsh safe) ----
    # First apply auto-alias, then allow overrides to override
    local apt_pkg="$(_pm_alias "$pkg" apt)"
    local pacman_pkg="$(_pm_alias "$pkg" pacman)"
    local apk_pkg="$(_pm_alias "$pkg" apk)"
    local termux_pkg="$(_pm_alias "$pkg" termux)"
    local dnf_pkg="$(_pm_alias "$pkg" dnf)"
    local zypper_pkg="$(_pm_alias "$pkg" zypper)"
    local brew_pkg="$(_pm_alias "$pkg" brew)"
    local winget_pkg="$(_pm_alias "$pkg" winget)"

    [[ "$pkg" == "openssl" ]] && termux_pkg="openssl-tool"

    if [[ -n "$overrides" ]]; then
        local rest="$overrides,"
        local pair key val
        while [[ -n "$rest" ]]; do
            pair="${rest%%,*}"
            rest="${rest#*,}"
            [[ -z "$pair" ]] && continue
            key="${pair%%=*}"
            val="${pair#*=}"
            # trim surrounding spaces
            key="${key#"${key%%[![:space:]]*}"}"
            key="${key%"${key##*[![:space:]]}"}"
            val="${val#"${val%%[![:space:]]*}"}"
            val="${val%"${val##*[![:space:]]}"}"
            case "$key" in
                apt)    apt_pkg="$val" ;;
                pacman) pacman_pkg="$val" ;;
                apk)    apk_pkg="$val" ;;
                termux) termux_pkg="$val" ;;
                dnf)    dnf_pkg="$val" ;;
                zypper) zypper_pkg="$val" ;;
                brew)   brew_pkg="$val" ;;
                winget) winget_pkg="$val" ;;
                *)
                    echo "[pkg_manager] เตือน: ไม่รู้จัก override key '$key' (ข้าม)" >&2
                    ;;
            esac
        done
    fi

    # 1) เช็คว่าติดตั้งแล้วหรือยัง (จาก binary name)
    if command -v "$bin" >/dev/null 2>&1; then
        echo "[pkg_manager] '$pkg' ติดตั้งอยู่แล้ว (พบ binary '$bin') ✅"
        return 0
    fi

    if [[ "$check_only" -eq 1 ]]; then
        echo "[pkg_manager] '$pkg' ยังไม่ได้ติดตั้ง (check-only, ไม่ได้ลงให้)" >&2
        return 1
    fi

    # 2) ตรวจจับ environment แล้วเลือก package manager จริงที่มีอยู่
    local env
    env="$(_pm_detect_env)"
    echo "[pkg_manager] Environment: $env | กำลังติดตั้ง '$pkg' ..."

    local rc=0
    case "$env" in
        TERMUX|MUMU|OPPO|REDMI)
            if command -v pkg >/dev/null 2>&1; then
                if [[ "$do_update" -eq 1 ]]; then
                    pkg update -y && pkg upgrade -y && pkg install -y "$termux_pkg"
                else
                    pkg install -y "$termux_pkg"
                fi
                rc=$?
            else
                _pm_install_unix "$do_update" "$apt_pkg" "$pacman_pkg" "$apk_pkg" "$dnf_pkg" "$zypper_pkg" "$brew_pkg"
                rc=$?
            fi
            ;;
        GIT-BASH|MSYS2)
            if command -v pacman >/dev/null 2>&1; then
                if [[ "$do_update" -eq 1 ]]; then
                    pacman -Syu --needed --noconfirm "$pacman_pkg"
                else
                    pacman -S --needed --noconfirm "$pacman_pkg"
                fi
                rc=$?
            elif command -v powershell.exe >/dev/null 2>&1; then
                powershell.exe -NoProfile -Command \
                    "winget install --id $winget_pkg -e --accept-source-agreements --accept-package-agreements"
                rc=$?
            else
                echo "[pkg_manager] ไม่พบ pacman หรือ powershell.exe บน $env นี้ ติดตั้งเองนะ" >&2
                return 1
            fi
            ;;
        WSL|WSL2|DICE-LAB|LINUX|KALI|ACODEX|MACOS)
            _pm_install_unix "$do_update" "$apt_pkg" "$pacman_pkg" "$apk_pkg" "$dnf_pkg" "$zypper_pkg" "$brew_pkg"
            rc=$?
            ;;
        *)
            echo "[pkg_manager] เตือน: ไม่รู้จัก \$JOE_ENV='$env' → ลองตรวจหา package manager อัตโนมัติ" >&2
            _pm_install_unix "$do_update" "$apt_pkg" "$pacman_pkg" "$apk_pkg" "$dnf_pkg" "$zypper_pkg" "$brew_pkg"
            rc=$?
            ;;
    esac

    if [[ "$rc" -ne 0 ]]; then
        echo "[pkg_manager] คำสั่งติดตั้ง '$pkg' ล้มเหลว (exit $rc) ❌" >&2
        return "$rc"
    fi

    # 3) ยืนยันผล
    if command -v "$bin" >/dev/null 2>&1; then
        echo "[pkg_manager] '$pkg' ติดตั้งสำเร็จ ✅"
        return 0
    else
        echo "[pkg_manager] ติดตั้ง '$pkg' เสร็จแล้วแต่ไม่พบ binary '$bin' ❌ (เช็คชื่อ binary/package อีกที)" >&2
        return 1
    fi
}

pkg_() {
    pkg_manager "$@" || return 1
}
