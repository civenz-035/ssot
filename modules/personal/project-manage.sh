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

# NoneIT Agent unified launcher (web/server, CLI par, desktop app, mobile Expo, APK send)
noneit() {
    local dir="${nit:-${APP_DIR:-$HOME/projects/noneit-agent}}"
    local host="127.0.0.1"
    local port="8000"
    local url="http://${host}:${port}"
    local venv=".venv/bin/python3"

    if [[ "${JOE_ENV:-}" == "GIT-BASH" ]]; then
        venv=".venv/Scripts/python"
    fi

    case "${1:-}" in
        send|--send)
            case "${2:-}" in
                -h|--help|help)
                    echo "Usage: noneit send <file.apk>  (alias: app-send)"
                    echo "  Copies <file.apk> to termux:\$htm via scp."
                    return 0
                    ;;
            esac
            local apk="${2:-}"
            local dest="termux:${htm:-}"
            [[ -n "$apk" ]] || { echo "Usage: noneit send <file.apk>"; return 1; }
            [[ -f "$apk" ]] || { echo "not found: $apk"; return 1; }
            scp "$apk" "$dest" && echo "copied $(basename "$apk") to termux"
            return $?
            ;;
        -h|--help|help)
            cat <<'EOF'
Usage: noneit <command> [args]

  start | (empty)                               Start server + open Web UI
  par    {dice-lab|-d | localhost|-l}           Run CLI client (alias: par)
  app    {run|-r | build|-b | unpack|-u}        Desktop app / Electron (alias: app)
  mobile {start|android|web|export|test|check}  Mobile app / Expo
  send   <file.apk>                             Copy APK to termux (alias: app-send)

Tips:
  noneit <command> -h                           Show help for a subcommand
  noneit                                        Same as: noneit start
EOF
            return 0
            ;;
    esac

    cd "$dir" || { echo "Directory not found: $dir"; return 1; }

    case "${1:-}" in
        start|--start|"")
            if command -v xdg-open >/dev/null 2>&1; then
                (sleep 2 && xdg-open "$url") >/dev/null 2>&1 &
            elif [[ "${JOE_ENV:-}" == "GIT-BASH" ]]; then
                (sleep 2 && start "" "$url") >/dev/null 2>&1 &
            fi
            ./start.sh
            ;;
        par|--par)
            case "${2:-}" in
                -h|--help|help)
                    cat <<'EOF'
Usage: noneit par <target>  (alias: par)

  dice-lab | -d | --cloud | -c     Connect to http://dice-lab:8000
  localhost | -l | -lc | --local   Connect to http://127.0.0.1:8000
EOF
                    return 0
                    ;;
                dice-lab|-d|--cloud|-c)
                    host="dice-lab"
                    ;;
                localhost|-lc|--local|-l)
                    host="127.0.0.1"
                    ;;
                *)
                    echo "Usage: noneit par {dice-lab|-d | localhost|-l}"
                    return 1
                    ;;
            esac
            url="http://${host}:${port}"
            "$venv" -m par --url "$url"
            ;;
        app|--app)
            case "${2:-}" in
                -h|--help|help)
                    cat <<'EOF'
Usage: noneit app <action>  (alias: app)

  run    | -r | --rundev      npm --prefix desktop start
  build  | -b | --builddir    npm --prefix desktop run dist:dir
  unpack | -u | --unpack      Run win-unpacked "NoneIT Agent.exe"
EOF
                    return 0
                    ;;
                run|-r|--rundev)
                    npm --prefix desktop start
                    ;;
                build|-b|--builddir)
                    npm --prefix desktop run dist:dir
                    ;;
                unpack|-u|--unpack)
                    ./desktop/release/win-unpacked/"NoneIT Agent.exe"
                    ;;
                *)
                    echo "Usage: noneit app {run|-r | build|-b | unpack|-u}"
                    return 1
                    ;;
            esac
            ;;
        mobile|--mobile)
            case "${2:-}" in
                -h|--help|help)
                    cat <<'EOF'
Usage: noneit mobile <action>

  start   | ""              npm --prefix mobile start (Expo dev)
  android | -a              npm --prefix mobile run android
  web     | -w              npm --prefix mobile run web
  export  | -e              cd mobile && npx expo export --platform web
  test    | -t              npm --prefix mobile test -- --ci
  check   | -c | typecheck  npm --prefix mobile run typecheck
EOF
                    return 0
                    ;;
                start|"")
                    npm --prefix mobile start
                    ;;
                android|-a)
                    npm --prefix mobile run android
                    ;;
                web|-w)
                    npm --prefix mobile run web
                    ;;
                export|-e)
                    (cd mobile && npx expo export --platform web)
                    ;;
                test|-t)
                    npm --prefix mobile test -- --ci
                    ;;
                check|-c|typecheck)
                    npm --prefix mobile run typecheck
                    ;;
                *)
                    echo "Usage: noneit mobile {start|android|web|export|test|check}"
                    return 1
                    ;;
            esac
            ;;
        *)
            echo "Unknown command: $1"
            echo "Try: noneit --help"
            return 1
            ;;
    esac
}

# Backwards-compatible shortcuts
par()      { noneit par "$@"; }
app()      { noneit app "$@"; }
app-send() { noneit send "$@"; }
