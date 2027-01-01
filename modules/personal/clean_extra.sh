del_cache(){
    sudo apt-get clean
    sudo apt-get autoremove -y
    rm -rf ~/.cache/*
    sudo rm -rf /tmp/*
    echo "Done!"
    echo "Free space: $(df -h / | awk 'NR==2 {print $4}')"
    df -h /
}
alias cc='del_cache'

pgb(){
    if [[ "$#" -gt 0 ]]; then
        g "$@"
    fi
    
    rm -rf "$hpc/ssot/" && cn lg b "removed hpc/ssot " && \
    cp -r "$hwsl/ssot/" "$hpc" && cn 45 b "done copy ssot from wsl to hpc" 
}

alias ssh_ad="$SSOT/bootstrap/scripts/ssh_audit.sh"

find_(){
		local tar=${1:-}
		local files f 
		files=$(find "$tar" -type f -iname "*$2*" | sort)
		for f in ${files[@]}; do
			echo $f
		done	
}

# รายการ Symlink ทั้งหมดภายใต้การจัดการของ SSOT
SSOT="${SSOT:-$HOME/projects/ssot}"
ssot_link=(
    "$HOME/.bashrc"
    "$HOME/.zshrc"
    "$HOME/.local/bin/joe"
    "$HOME/.local/bin/node-status"
    "$HOME/.local/bin/node-register"
    "$HOME/.local/bin/dashboard"
    "$HOME/.local/bin/env-manager"
    "$HOME/.local/bin/mesh-sync"
    "$HOME/.local/bin/vault"
    "$HOME/.local/bin/env"
    "$SSOT/.env"
    "$SSOT/.env.secret"
)

link_check(){
    local link_to=""
    local f_path=""
    for f in "${ssot_link[@]}"; do
        f_path="${f/#$HOME/\~}"
        if [[ -L "$f" ]]; then
            link_to=$(readlink "$f" 2>/dev/null)
            if [[ -e "$f" ]]; then
                cn 250 b "$f_path -> $(cn lg "" "${link_to/#$HOME/\~}")"
            else
                cn 1 b "$f_path -> $(cn 1 "" "${link_to/#$HOME/\~} [BROKEN]")"
            fi
        elif [[ -e "$f" ]]; then
            cn 214 b "$f_path not a symlink (regular file)"
        else
            cn 240 b "$f_path not found"
        fi
    done
}


# ─── Inner helpers: native symlink + link map applicator ─────────────────────
_ssot_ln_sf(){
    local src="$1" dst="$2"
    if [[ "${JOE_ENV:-}" == "GIT-BASH" || "${JOE_ENV:-}" == "MSYS2" || -n "${MSYSTEM:-}" ]]; then
        MSYS=winsymlinks:nativestrict ln -sf "$src" "$dst"
    else
        ln -sf "$src" "$dst"
    fi
}

_ssot_apply_links(){
    local home_dir="$1" force="$2"
    local -n _links_ref="$3"
    local target target_path source

    for target in "${!_links_ref[@]}"; do
        target_path="${target/#$home_dir/\~}"
        if [[ -L "$target" ]]; then
            rm -f "$target" && cn 250 b "cleaned symlink: $target_path"
        elif [[ -e "$target" ]]; then
            if [[ "$force" == "1" ]]; then
                rm -f "$target" && cn 250 b "removed regular file: $target_path"
            else
                cn 214 b "skip non-symlink (preserving): $target_path"
            fi
        fi
    done

    mkdir -p "$home_dir/.local/bin"

    for target in "${!_links_ref[@]}"; do
        source="${_links_ref[$target]}"
        if [[ -e "$target" && ! -L "$target" ]]; then
            continue
        fi
        if [[ -e "$source" ]]; then
            _ssot_ln_sf "$source" "$target" && cn lg b "linked ${source/#$home_dir/\~} -> ${target/#$home_dir/\~}"
        else
            cn 1 b "source not found: ${source/#$home_dir/\~}"
        fi
    done
}

# ─── Inner helper: run one subcommand for a given HOME_DIR ───────────────────
_link_all_run(){
    local HOME_DIR="$1"; shift    # first arg = resolved home path
    local subcmd="$1";  shift     # second arg = subcommand flag
    local extra_arg="${1:-}"      # optional arg (e.g. directory for -c, or -f)
    local force="0"
    if [[ "$extra_arg" == "-f" || "$extra_arg" == "--force" ]]; then
        force="1"
        extra_arg="${2:-}"
    fi

    cn 45 b "── [${HOME_DIR}] ──"

    case "$subcmd" in
        -r|--relink-ssot)
            local ssot_dir="$HOME_DIR/ssot"
            local node_host="${MY_DEVICE:-$(echo "${JOE_ENV:-wsl2}" | tr '[:upper:]' '[:lower:]')}"
            [[ "$node_host" == "window" ]] && node_host="$(echo "${JOE_ENV:-git-bash}" | tr '[:upper:]' '[:lower:]')"

            if [[ ! -d "$ssot_dir" ]]; then
                cn 1 b "SSOT directory not found: $ssot_dir"; return 1
            fi

            local bashrc_src="$ssot_dir/profiles/$node_host/.bashrc"
            if [[ ( "$node_host" == "git-bash" || "$node_host" == "msys2" ) && -f "$ssot_dir/profiles/_common/windows-bashrc" ]]; then
                bashrc_src="$ssot_dir/profiles/_common/windows-bashrc"
            fi

            local -A links=(
                ["$HOME_DIR/.bashrc"]="$bashrc_src"
                ["$HOME_DIR/.local/bin/joe"]="$ssot_dir/joe.sh"
                ["$HOME_DIR/.local/bin/node-status"]="$ssot_dir/bootstrap/nodes/node-status.sh"
                ["$HOME_DIR/.local/bin/node-register"]="$ssot_dir/bootstrap/nodes/node-register.sh"
                ["$HOME_DIR/.local/bin/dashboard"]="$ssot_dir/bin/dashboard.sh"
                ["$HOME_DIR/.local/bin/env-manager"]="$ssot_dir/bin/env-manager.sh"
                ["$HOME_DIR/.local/bin/mesh-sync"]="$ssot_dir/bin/mesh-sync.sh"
                ["$HOME_DIR/.local/bin/cltui"]="$ssot_dir/bin/dist-tui.sh"
                ["$HOME_DIR/.local/bin/vault"]="$ssot_dir/bootstrap/vault/ssot-vault.sh"
                ["$HOME_DIR/.local/bin/env"]="$ssot_dir/bootstrap/templates/env"
                ["$ssot_dir/.env"]="$HOME_DIR/.env"
                ["$ssot_dir/.env.secret"]="$HOME_DIR/.env.secret"
            )
            if [[ -f "$ssot_dir/profiles/$node_host/.zshrc" ]]; then
                links["$HOME_DIR/.zshrc"]="$ssot_dir/profiles/$node_host/.zshrc"
            fi

            _ssot_apply_links "$HOME_DIR" "$force" links
            ;;

        -rm|--relink-math)
            local mth_dir="${mhp:-$HOME_DIR/.maths-helper}"

            if [[ ! -d "$mth_dir" ]]; then
                cn 1 b "maths helper not found: $mth_dir"; return 1
            fi

            local -A links=(
                ["$HOME_DIR/.local/bin/mth"]="$mth_dir/bin/mth"
                ["$HOME_DIR/.local/bin/slv"]="$mth_dir/bin/slv"
                ["$HOME_DIR/.local/bin/cals"]="$mth_dir/bin/mth"
                ["$HOME_DIR/.local/bin/solve"]="$mth_dir/bin/slv"
                ["$mth_dir/.env"]="$HOME_DIR/.env"
                ["$mth_dir/.env.secret"]="$HOME_DIR/.env.secret"
            )

            _ssot_apply_links "$HOME_DIR" "$force" links
            ;;

        -c|--check)
            local directory="${extra_arg:-$HOME_DIR/.local/bin}"
            if [[ ! -d "$directory" ]]; then
                cn 1 b "directory not found: $directory"; return 1
            fi
            local count=0
            local file_to=""
            while IFS= read -r -d '' f; do
                file_to=$(readlink "$f" 2>/dev/null)
                if [[ -e "$f" ]]; then
                    cn 250 b "${f/#$HOME_DIR/\~} -> $(cn 45 b "${file_to/#$HOME_DIR/\~}")"
                else
                    cn 1 b "${f/#$HOME_DIR/\~} -> $(cn 1 b "${file_to/#$HOME_DIR/\~} [BROKEN]")"
                fi
                (( count++ ))
            done < <(find "$directory" -maxdepth 1 -type l -print0 2>/dev/null)
            [[ $count -eq 0 ]] && echo "No links found in $directory" || echo "Total links: $count"
            ;;

        -s|--show)
            _link_all_run "$HOME_DIR" -c "$HOME_DIR/.local/bin"
            ;;

        *)
            echo "Usage: link_all {[-wsl|-wsl2|-gb]...} [-f|--force] {-r|--relink-ssot | -rm|--relink-math | -c|--check [dir] | -s|--show}"
            ;;
    esac
}
alias ssot-link='_link_all_run'


# ─── Public entry: collect devices → loop ────────────────────────────────────
link_all(){
    local -a devices=()   # เก็บ resolved home paths ทุก device ที่ระบุ
    local subcmd=""
    local extra_arg=""
    local force_flag=""

    # Phase 1: collect device flags & optional -f (รับได้หลายตัว ลำดับใดก็ได้)
    while (( $# > 0 )); do
        case "$1" in
            -wsl|--wsl)      devices+=("${hwsl:-$HOME}");  shift ;;
            -wsl2|--wsl2)    devices+=("${hwsl2:-$HOME}"); shift ;;
            -gb|--git-bash)  devices+=("${hpc:-$HOME}");   shift ;;
            -f|--force)      force_flag="-f";              shift ;;
            *) break ;;
        esac
    done

    # ถ้าไม่ได้ระบุ device เลย → ใช้ current HOME
    [[ ${#devices[@]} -eq 0 ]] && devices+=("$HOME")

    # Phase 2: parse subcommand
    subcmd="${1:-}"; shift || true
    while (( $# > 0 )); do
        case "$1" in
            -f|--force) force_flag="-f"; shift ;;
            *) extra_arg="$1"; shift ;;
        esac
    done

    # Phase 3: run subcommand for each device
    for HOME_DIR in "${devices[@]}"; do
        if [[ -n "$force_flag" ]]; then
            _link_all_run "$HOME_DIR" "$subcmd" "$force_flag" "$extra_arg"
        else
            _link_all_run "$HOME_DIR" "$subcmd" "$extra_arg"
        fi
    done
}

# STAGE 4 — Wire Shell Profile
# ============================================================
link-shell() {
    local profile_name src_rc rc
    local -a shell_rcs

    if [[ -z "${1:-}" ]]; then
        echo "Usage: link-shell <profile>" >&2
        return 1
    fi
    if [[ -z "${SSOT:-}" ]]; then
        echo "Error: SSOT is not set" >&2
        return 1
    fi

    profile_name=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
    local profile_dir="$SSOT/profiles/$profile_name"

    case "$profile_name" in
        wsl|wsl2|git-bash|msys2|dice-lab|acodex|userland|linux)
            shell_rcs=("$HOME/.bashrc" "$HOME/.zshrc")
            ;;
        *)
            shell_rcs=("$HOME/.zshrc" "$HOME/.bashrc")
            ;;
    esac

    for rc in "${shell_rcs[@]}"; do
        src_rc="$profile_dir/$(basename "$rc")"
        if [[ ! -e "$src_rc" && ! -L "$src_rc" ]]; then
            echo "skip: missing $src_rc"
            continue
        fi
        rm -f -- "$rc" && echo "deleted $rc"
        ln -sf -- "$src_rc" "$rc" && echo "done link $rc"
    done
}
_link_profile() {
    local target="$1"
    local src="$2"
    local use_copy="${3:-false}"
    
    [[ ! -f "$src" ]] && return 0
    
    # Guard: auto-strip CRLF from source template if present
    if grep -q $'\r' "$src" 2>/dev/null; then
        sed -i 's/\r$//' "$src" 2>/dev/null || true
    fi
    
    # Windows: use copy instead of symlink (ln -s doesn't work properly)
    if [[ "$use_copy" == "true" ]] || [[ "$JOE_ENV" == "MSYS2" ]] || [[ "$JOE_ENV" == "GIT-BASH" ]]; then
        if [[ -f "$target" ]] && [[ ! -L "$target" ]]; then
            local bak="${target}.bak.$(date +%s)"
            cp "$target" "$bak" 2>/dev/null || true
            warn "Backed up existing $target → $bak"
        fi
        cp -f "$src" "$target"
        ok "$target → $src (copied)"
        return 0
    fi
    
    # Unix: use symlink
    if [[ -L "$target" ]]; then
        local curr
        curr="$(readlink "$target")"
        if [[ "$curr" == "$src" ]]; then
            ok "$target already linked to correct profile"
            return 0
        else
            rm -f "$target"
            ln -sf "$src" "$target"
            ok "$target re-linked → $src"
            return 0
        fi
    elif [[ -f "$target" ]]; then
        local bak="${target}.bak.$(date +%s)"
        cp "$target" "$bak"
        warn "Backed up existing $target → $bak"
        rm -f "$target"  # Must remove before ln -sf can replace regular file
    fi
    ln -sf "$src" "$target"
    ok "$target → $src (symlinked)"
}