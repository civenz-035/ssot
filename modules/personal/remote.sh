#!/usr/bin/env bash
# ------------------------------------------------------------
# File: remote.sh
# ------------------------------------------------------------

#auto run on window side




# ฟังก์ชันดึง PID จากหมายเลข Port บน Git Bash (Windows)
get_pid() {
    local port=$1
    netstat -ano | tr -d '\r' | awk -v p=":${port}$" '$2 ~ p && $4 == "LISTENING" {print $5; exit}'
}

# ฟังก์ชันเช็ค Port ถ้ายังไม่มี PID ให้สั่งรันคำสั่งที่กำหนด
ensure_port_running() {
    local port=$1
    shift
    local start_cmd="$@"

    local pid=$(get_port_pid "$port")

    if [ -z "$pid" ]; then
        echo "[Port $port] ไม่พบโปรเซส กำลังสั่งรัน: $start_cmd"
        eval "$start_cmd"
    else
        echo "[Port $port] รันอยู่แล้ว (PID: $pid)"
    fi
}

#ssh hekper
dl="ssh dice-lab"


#personal-agent-remote
cupid_cmd(){
    cd $agent_dir
    python -m par "$@"
}

cupid(){

   
            case "$1" in
                -h|--help) cupid_cmd --help ;;
                *) cupid_cmd "$@"
            esac
            
}