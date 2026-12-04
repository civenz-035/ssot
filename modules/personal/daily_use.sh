#!/usr/bin/env bash

# --  ใไฟล์สำหรับสร้าง คอมมานไว้ใช้ส่วนตัวเพื่อนความรวดเร๋วแบบไม่เป็นทางการ
bep20(){
	local ads=${BEP20_BK:?'not found'}
		echo $ads
		cb_copy "$ads"
}


alias dice="bash $sim/bin/roll.sh"
alias dicepy="$_py $sim/bin/roll.py"
alias dcf='micro $sim/config/dice.env'

banner_(){
	local _bn_='
🎲 DICE SIMULATOR SHORTCUT (d)
─────────────────────────────────────────────────────────────
Commands:
  d -py [args...]          Run simulator (Python engine)
  d -sh [args...]          Run simulator (Bash engine)
  d -cc [calc-args...]     BaseBet & Risk Calculator
  d -sv                    Start Web Config Editor UI
  d -mn                    เมนูแบบกดเลข (presets 3 พระโซน + รัน/บันทึก)
  d -h                     Show this help banner

─────────────────────────────────────────────────────────────
Calculator Flags (d -cc):
  -b,  --balance <num>     Starting balance (e.g. 10000)
  -m,  --mul <float>       Loss multiplier (e.g. 1.06, 2.0)
  -c,  --chance <pct>      Win chance % (e.g. 49.5, 3.96)
  -n,  --max-loss-n <N>    Manual streak target (จุดพัง N ไม้)
  -r,  --risk <prob>       Risk threshold for Auto N (0.001=0.1%, 0.0001=0.01%)
  -cov,--coverage <pct>    Balance coverage fraction (1.0 = 100%, 0.8 = 80%)
       --save              Auto-save solved BaseBet & N to config/dice.env

─────────────────────────────────────────────────────────────
Examples:
  # 1) Auto N from risk threshold (คำนวณ N อัตโนมัติจาก Risk):
  d -cc -b 10000 -m 2.0 -c 49.5 --risk 0.0001

  # 2) Manual Target N (กำหนดจุดพัง N ไม้ตรงๆ):
  d -cc -b 10000 -m 1.06 -c 3.96 -n 50

  # 3) Budget 80% coverage + Save to config:
  d -cc -b 10000 -m 1.06 -c 3.96 -n 50 -cov 0.8 --save
'
echo "$_bn_"
}

d(){
	local dice_dir="$sim/bin"
	local type=$1
	shift
	
	case "$type" in
		-sh|--bash)
				bash "$dice_dir/roll.sh" "$@"
				;;
		-py|--python)
				$_py "$dice_dir/roll.py" "$@"
				;;
		-cc|--cals)
				$_py "$dice_dir/roll.py" calc "$@"
				;;
		-sv|--server)
				cd "$$sim" && $_py server/dice-server.py
				;;
		-mn|--menu)
				bash "$sim/bin/menu.sh"
				;;
		-h|--help)
				banner_ 
				;;
	esac	
	
	
	
}


gclone() {
    local proj="${1:-ssot}"
    
    # เลื่อน argument เพื่อดึงตัวถัดไปมาใช้
    # หากมีการส่ง $1 มา ให้ตัด $1 ทิ้ง เพื่อให้ $@ เหลือเฉพาะค่าที่จะส่งต่อให้ installer
    [ $# -gt 0 ] && shift

    local dir=""
    local url=""
    local installer=""

    case "$proj" in
        ssot|-ssot|--SSOT)
            dir="$HOME/ssot"
            url="https://github.com/civenz-035/ssot.git"
            installer="$dir/bootstrap/install.sh"
            ;;
        mhp|-mhp|--maths-helper)
            dir="$HOME/.maths-helper"
            url="https://github.com/civenz-035/maths-helper.git"
            installer="$dir/install.sh"
            ;;
        sim|-sim|--simulator)
            dir="$HOME/simulator"
            url="https://github.com/civenz-035/math-simulator.git"
            installer="$dir/install.sh"
            ;;
        *)
            echo "Error: Unknown project '$proj'" >&2
            return 1
            ;;
    esac

    if ! command -v git >/dev/null 2>&1; then
        echo "Error: git is not installed." >&2
        return 1
    fi

    if [ -d "$dir" ]; then
        echo "Directory '$dir' already exists. Updating via git pull..."
        git -C "$dir" pull && bash "$installer" "$@"
    else
        echo "Cloning $proj into$dir..."
        git clone "$url" "$dir" && perm "$installer" && bash "$installer" "$@"
    fi
}

multi_git_manager() {
    local selected_projects=()
    local git_args=()
    
    # 0. อ้างอิงตัวแปรสภาพแวดล้อม SSOT เป็นหลัก (Fallback เข้า Path เริ่มต้น)
    local ssot_dir="${SSOT_DIR:-$HOME/ssot}"
    local simulator_dir="${DICE_SIM_DIR:-${sim:-$HOME/simulator}}"
    local maths_dir="${MATHS_HELPER_DIR:-$HOME/.maths-helper}"

    # 1. คัดแยกชื่อโปรเจกต์
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -ssot|--SSOT|--ssot|ssot)
                selected_projects+=("ssot:$ssot_dir")
                shift
                ;;
            -sim|--simulator|-d|--dice-simulator|sim|simulator)
                selected_projects+=("simulator:$simulator_dir")
                shift
                ;;
            -mhp|--maths|-m|--maths-helper|maths)
                selected_projects+=("maths-helper:$maths_dir")
                shift
                ;;
            -a|--all|all)
                selected_projects=(
                    "ssot:$ssot_dir"
                    "simulator:$simulator_dir"
                    "maths-helper:$maths_dir"
                )
                shift
                ;;
            *)
                git_args=("$@")
                break
                ;;
        esac
    done

    # 2. Default: เหมาหมดทุกโปรเจกต์ ถ้าไม่ได้ระบุ
    if [ ${#selected_projects[@]} -eq 0 ]; then
        selected_projects=(
            "ssot:$ssot_dir"
            "simulator:$simulator_dir"
            "maths-helper:$maths_dir"
        )
    fi

    # Default: ถ้าไม่มีคำสั่ง Git ให้ใช้ Quick Status (-q)
    if [ ${#git_args[@]} -eq 0 ]; then
        git_args=("-q")
    fi

    # 3. วนลูปประมวลผลคำสั่ง Git
    set -- "${git_args[@]}"

    while [[ $# -gt 0 ]]; do
        local cmd="$1"
        local shift_count=1
        local commit_msg="update"

        # ตรวจสอบ Message ของ -ac อย่างปลอดภัย (ไม่กลืนคำสั่งถัดไป)
        if [[ "$cmd" == "-ac" || "$cmd" == "--add-commit" || "$cmd" == "-sync" || "$cmd" == "--sync" ]]; then
            if [[ -n "${2:-}" && "$2" != -* ]]; then
                commit_msg="$2"
                shift_count=2
            fi
        fi

        for item in "${selected_projects[@]}"; do
            local p_name="${item%%:*}"
            local p_dir="${item#*:}"

            if [ ! -d "$p_dir" ]; then
                echo "⚠️ ไม่พบโฟลเดอร์สำหรับ $p_name ที่ $p_dir"
                continue
            fi

            # ดึงชื่อ branch ปัจจุบันเพื่อแสดงผล
            local current_branch
            current_branch="$(git -C "$p_dir" rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown")"

            case "$cmd" in
                -q|--quick-status)
                    cn lg b "[$p_name @ $current_branch]"
                    git -C "$p_dir" status -sb
                    echo ""
                    ;;
                -s|--status)
                    cn lg b "GIT STATUS: $p_name ($current_branch)"
                    git -C "$p_dir" status
                    cn 235 b "-------------------------------"
                    echo ""
                    ;;
                -pu|--pull)
                    cn lg b "PULLING: $p_name ($current_branch)"
                    git -C "$p_dir" pull --rebase
                    cn 235 b "-------------------------------"
                    echo ""
                    ;;
                -p|--push)
                    cn lg b "PUSHING: $p_name ($current_branch)"
                    git -C "$p_dir" push
                    cn 235 b "-------------------------------"
                    echo ""
                    ;;
                -ac|--add-commit)
                    cn lg b "ADD & COMMIT: $p_name ($current_branch) -> \"$commit_msg\""
                    git -C "$p_dir" add -A
                    # ตรวจสอบก่อนว่ามีอะไรให้ commit หรือไม่ ป้องกัน error แดงหลอก
                    if git -C "$p_dir" diff --cached --quiet; then
                        echo "  (No changes to commit)"
                    else
                        git -C "$p_dir" commit -m "$commit_msg"
                    fi
                    cn 235 b "-------------------------------"
                    echo ""
                    ;;
                -sync|--sync)
                    cn lg b "FULL SYNC: $p_name ($current_branch)"
                    echo "1. Adding and committing..."
                    git -C "$p_dir" add -A
                    if git -C "$p_dir" diff --cached --quiet; then
                        echo "  (Nothing to commit)"
                    else
                        git -C "$p_dir" commit -m "$commit_msg"
                    fi
                    echo "2. Pulling latest changes..."
                    if git -C "$p_dir" pull --rebase; then
                        echo "3. Pushing..."
                        git -C "$p_dir" push
                    else
                        echo "⚠️ Pull with rebase failed (check conflicts)"
                    fi
                    cn 235 b "-------------------------------"
                    echo ""
                    ;;
                *)
                    cn lg b "EXEC: git $@ in $p_name"
                    git -C "$p_dir" "$@"
                    cn 235 b "-------------------------------"
                    echo ""
                    shift_count=$#  # ส่ง arguments ที่เหลือให้คำสั่งนี้ทั้งหมด
                    ;;
            esac
        done

        shift "$shift_count"
    done
}
# ALIASES
alias gu='multi_git_manager'

quick_git_workflow(){
    local flag=""
    local msg="quick update of all projects"

    while [[ "$1" == -* ]]; do
        case "$1" in
            --exec)
                flag=1
                shift
                ;;
            --msg)
                if [[ -n "$2" && "$2" != -* ]]; then
                    msg="$2"
                    shift 2
                else
                    echo "Error: --msg requires an argument." >&2
                    return 1
                fi
                ;;
            --) # รองรับกรณีส่ง -- เพื่อจบการรับ Argument
                shift
                break
                ;;
            -[a-zA-Z]*) # รองรับ Short flag ทั้งแบบเดี่ยวและแบบรวมกัน เช่น -e, -m, -em, -me
                local arg="${1#-}" # ตัดขีดนำหน้าออก (เช่น "em" หรือ "me")
                shift
                
                local i=0
                while (( i < ${#arg} )); do
                    local char="${arg:i:1}"
                    case "$char" in
                        e)
                            flag=1
                            ;;
                        m)
                            # ตรวจสอบว่ามี Argument ถัดไปสำหรับ -m หรือไม่
                            if [[ -n "$1" && "$1" != -* ]]; then
                                msg="$1"
                                shift
                            else
                                echo "Error: -m requires an argument." >&2
                                return 1
                            fi
                            ;;
                        *)
                            echo "Unknown flag: -$char" >&2
                            return 1
                            ;;
                    esac
                    ((i++))
                done
                ;;
            *)
                echo "Unknown argument: $1" >&2
                return 1
                ;;
        esac
    done

    # รันคำสั่งหลักรอบเดียวจบ
    gt sync all --add -m "$msg"

    # ถ้ามี Flag -e หรือ --exec ให้รัน epp ต่อ
    if [[ -n "$flag" ]]; then
        epp
    fi
}

alias gg='quick_git_workflow'

git_note(){

    file_path="$hpc/Desktop/main_sync/git knowledge/Git basic.md"
    cat "$file_path"

}

mth_update(){
    bash  $sim/update.sh
 }

repo_() {
    local hpc="${hpc:-}"
    local hwsl="${HWSL:-${hwsl:-}}"
    local hwsl2="${HWSL2:-${hwsl2:-}}"   
    local repo_names=("ssot" ".maths-helper" "simulator" "colors_toolkit" "ez_colors")
    local HOME_PATH="$HOME"
    local collected_paths=()

    if (( $# == 0 )); then
        echo "Usage: repo_manager [-win] [-wsl] [-wsl2]" >&2
        return 1
    fi

    while (( $# > 0 )); do
        case "$1" in
            -win|win)   HOME_PATH="$hpc" ;;
            -wsl|wsl)   HOME_PATH="$hwsl" ;;
            -wsl2|wsl2) HOME_PATH="$hwsl2" ;;
            *)          HOME_PATH="$HOME" ;;
        esac

        # ส่งข้อความ UI ไปที่ Stderr (>&2) เพื่อไม่ให้ปนกับข้อมูลที่จะส่งออกไป
        echo "===============================" >&2
        echo " Checking Device: $1 (Path: $HOME_PATH)" >&2
        echo "===============================" >&2

        for repo_name in "${repo_names[@]}"; do
            local target_path="$HOME_PATH/$repo_name"
            if [[ -d "$target_path" ]]; then
                collected_paths+=("$target_path")
                echo "repository: $(cn lg b "$repo_name: $target_path")" >&2
                cn 235 b "-------------------------------" >&2
                echo "" >&2
            else
                cn r b "repo: $repo_name doesn't exist" >&2
                cn 235 b "-------------------------------" >&2
                echo "" >&2
            fi
        done
        shift
    done

    # จุดนี้คือการส่ง "เฉพาะ Path" ออกทาง Stdout ให้ตัวแปรข้างนอกมารับ
    printf '%s\n' "${collected_paths[@]}"
 }

sync_repo(){

    mapfile -t my_projects < <(repo_ "$1")
    for proj in "${my_projects[@]}"; do
        cp -r "$proj" "$2" && echo "copied: $(cn lg b "$proj to $2")"
    done
 }

# -- echo short cut

e2f() {
    local mode=""
    local file_path=""
    local no_newline=0
    local enable_escape=0

    # Parse options
    while (( $# > 0 )); do
        case "$1" in
            -w|--write|-a|--append)
                if (( $# < 2 )); then
                    command -v cn >/dev/null 2>&1 && cn r b "e2f: missing file path for $1" >&2 || echo "e2f: missing file path for $1" >&2
                    return 1
                fi
                mode="append"
                file_path="$2"
                shift 2
                ;;
            -o|-O|--override|--overwrite)
                if (( $# < 2 )); then
                    command -v cn >/dev/null 2>&1 && cn r b "e2f: missing file path for $1" >&2 || echo "e2f: missing file path for $1" >&2
                    return 1
                fi
                mode="override"
                file_path="$2"
                shift 2
                ;;
            -n|--no-newline)
                no_newline=1
                shift
                ;;
            -e)
                enable_escape=1
                shift
                ;;
            --no-expand)
                # Flag alias: ensures escape interpretation is disabled
                enable_escape=0
                shift
                ;;
            -h|--help)
                echo "Usage: e2f [OPTIONS] [FILE] [MESSAGE...]"
                echo "Options:"
                echo "  -w, --write, -a, --append <file>  Append message or stdin to file"
                echo "  -O, --override, -o <file>         Overwrite file with message or stdin"
                echo "  -n, --no-newline                  Do not output trailing newline"
                echo "  -e                                Enable backslash escape interpretation"
                echo "  --no-expand                       Disable escape interpretation (literal)"
                echo "  -h, --help                        Show this help message"
                return 0
                ;;
            --)
                shift
                break
                ;;
            *)
                break
                ;;
        esac
    done

    # Ensure target parent directory exists if writing to file
    if [[ -n "$file_path" ]]; then
        local target_dir
        target_dir="$(dirname "$file_path")"
        if [[ -n "$target_dir" && "$target_dir" != "." && ! -d "$target_dir" ]]; then
            mkdir -p "$target_dir" 2>/dev/null
        fi
    fi

    # Build format string
    local fmt="%s"
    (( enable_escape )) && fmt="%b"
    (( ! no_newline )) && fmt="${fmt}\n"

    # Route output based on mode and inputs
    if [[ "$mode" == "append" ]]; then
        if (( $# > 0 )); then
            printf "$fmt" "$*" >> "$file_path"
        elif [[ ! -t 0 ]]; then
            cat >> "$file_path"
        else
            touch "$file_path"
        fi
    elif [[ "$mode" == "override" ]]; then
        if (( $# > 0 )); then
            printf "$fmt" "$*" > "$file_path"
        elif [[ ! -t 0 ]]; then
            cat > "$file_path"
        else
            : > "$file_path"
        fi
    else
        # Default: stdout behavior
        if (( $# > 0 )); then
            printf "$fmt" "$*"
        elif [[ ! -t 0 ]]; then
            cat
        fi
    fi
 }

# -- get file path of function --
get_path() {

    local func_name="$@"
    local path=""
    for f in $func_name; do
       path+="$(wtf "$f" | awk 'NR==1 {print $7}')\n"
    done
    local output=$(printf "%b" "$path")
    cb_copy "$output"
    echo "$output"
 }
alias gp='get_path'
msyn_(){
	local src="win:$hpc/main_synce"
	local tar="tm:$htm"
	xfm pull $src $tar
 }

gbash_link(){
    local old_bashrc="$hpc/.bashrc"
    local old_zsh="$hpc/.zshrc"
    local ssot_bashrc="$hpc/ssot/profiles/git-bash/.bashrc"

    if [[ -f "$old_bashrc" || -f "$old_zsh" ]]; then
        rm -f "$old_bashrc" && echo "Removed existing .bashrc"
        rm -f "$old_zsh" && echo "Removed existing .zshrc"
    fi
    ln -s "$ssot_bashrc" "$old_bashrc" && echo "Linked $ssot_bashrc to $old_bashrc" &&
    readlink "$old_bashrc" && echo "Linked $ssot_bashrc to $old_zsh" 
    

       

 }

sound_cut_(){

    local out_dir="${hpc}/Desktop/sound"
    local input=${1:-}
    local input_name=$(basename "$input")
    local output_name=${2:-$input_name}

    ffmpeg -i "${input}" -vn -ar 44100 -ac 2 -b:a 192k "${out_dir}/${output_name}.mp3"
 }

 sc_(){
    local f=("$(find "/mnt/c/Users/User/Desktop/screenshots/screen/" -iname "*.mp4")")
    for f_ in "${f[@]}"; do
        echo "$f_"\n
        sound_cut "$f_"
    done    

 }

commit_all() {
    local msg="${1:-chore: auto update}"
    local projects=("whatsapp-gateway" "bedrock-mantle-proxy")
    local proj project_dir

    for proj in "${projects[@]}"; do
        project_dir="$HOME/$proj"
        [[ -d "$project_dir/.git" ]] || { echo "⚠️  Skip $proj (not a git repo)"; continue; }

        echo "=== $proj ==="
        if [[ -z "$(git -C "$project_dir" status --porcelain)" ]]; then
            echo "✓ clean (nothing to commit)"
            continue
        fi

        git -C "$project_dir" add -A && \
        git -C "$project_dir" commit -m "$msg" && \
        git -C "$project_dir" push
    done
}