#!/usr/bin/env bash
# ------------------------------------------------------------
# File: project-manage.sh
# ------------------------------------------------------------
penv() {
    local full_mode=false
    local args=()

    # 1. วนลูปคัดแยก Option ออกจากชื่อตัวแปร
    for arg in "$@"; do
        case "$arg" in
            -f|--full)
                full_mode=true
                ;;
            *)
                args+=("$arg") # เก็บเฉพาะชื่อตัวแปรที่ต้องการตรวจเช็ค
                ;;
        esac
    done

    # 2. ทำงานกับชื่อตัวแปรที่คัดเลือกมาแล้ว
    for var in "${args[@]}"; do
        if [ "$full_mode" = true ]; then
            # แสดงรูปแบบการ declare ตัวแปร (เช่น declare -- MY_VAR="value")
            declare -p "$var" | cut -d' ' -f3 2>/dev/null
        else
            # แสดงเฉพาะค่าข้างใน
            printenv "$var"
        fi
    done
}

my-pj() {
    local dir="${PROJECTS_DIR:-$HOME/projects}"
    local pj_name=()

    # วนลูปเฉพาะไดเรกทอรี (สังเกตเครื่องหมาย / ปิดท้าย)
    for d in "$dir"/*/; do
        [[ -d "$d" ]] || continue       # เช็คกันเหนียวว่าเป็นโฟลเดอร์จริง
        pj_name+=("$(basename "$d")")   # ตัดเอาเฉพาะชื่อโฟลเดอร์ ไม่เอา path ยาว ๆ
    done

    # วนลูปแสดงผล
    for pp in "${pj_name[@]}"; do
        cn lr b --bg 235 " $pp "
    done
}

# desktop app
app() {
    local dir="${APP_DIR:-$HOME/projects/noneit-agent}"
    cd "$dir"
    case "$1" in
        run|-r|--rundav)    
          
            npm --prefix desktop start
            ;;
        build|-b|--builddir)

            npm --prefix desktop run dist:dir
            ;;
        uupack|-u|--unpack)
            ./desktop/release/win-unpacked/"NoneIT Agent.exe"
            ;;
        *) 
            echo "Usage: app {run|build|unpack}"
            ;;     
    esac
}

#declare -p BEDROCK_PROXY_HOST | cut -d' ' -f3

#- copy app.apk from pc to termux

app-send(){
 
    local app_dir="/c/Users/User/Downloads"
    local apk="$1"
    local dest="termux:$htm"
     [[ -f "$apk" ]] || { echo "not found: $apk"; return 1; }
    scp "$apk" "$dest"
    echo "copied $(basename "$apk") to termux"

}


par(){
    
    local host="${1:-dice-lab}"
    local port="${2:-8000}"
    local url="http://${host}:${port}"
    local venv=".venv/bin/python3"
    if [[ $JOE_ENV == GIT-BASH ]]; then
        venv=".venv/Scripts/python"
    fi
    local nit="${nit:-$HOME/projects/noneit-agent}"
    cd $nit
    "$venv" -m par --url "$url"
    
}