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
check_port() {
    local port=$1
    shift
    local start_cmd="$@"

    local pid=$(get_pid "$port")

    if [ -z "$pid" ]; then
        echo "[Port $port] ไม่พบโปรเซส กำลังสั่งรัน: $start_cmd"
        eval "$start_cmd"
    else
        echo "[Port $port] รันอยู่แล้ว (PID: $pid)"
    fi
}

#ssh helper



#cloudphone (reads NODE_CLOUDPHONE_* from SSOT bootstrap/nodes/cloudphone.node.env)
_cloudphone_require_ssot() {
    if [ -z "${NODE_CLOUDPHONE_INSTANCE_ID:-}" ] || [ -z "${NODE_CLOUDPHONE_REGION:-}" ]; then
        local _node_env="${SSOT:-$HOME/projects/ssot}/bootstrap/nodes/cloudphone.node.env"
        if [ -f "$_node_env" ]; then
            # shellcheck disable=SC1090
            source "$_node_env"
        else
            echo "ไม่พบ SSOT node file: $_node_env" >&2
            return 1
        fi
    fi
}

_cloudphone_aws() {
    _cloudphone_require_ssot || return 1
    aws ec2 "$@" \
        --profile "${NODE_CLOUDPHONE_PROFILE:-cloudphone}" \
        --region "${NODE_CLOUDPHONE_REGION}"
}

_cloudphone_ssh() {
    _cloudphone_require_ssot || return 1
    local key="${NODE_CLOUDPHONE_SSH_KEY:-$HOME/.ssh/cloudphone-key.pem}"
    local host="${NODE_CLOUDPHONE_IP:-cloudphone}"
    local user="${NODE_CLOUDPHONE_USER:-ubuntu}"
    local port="${NODE_CLOUDPHONE_PORT:-22}"
    ssh -i "$key" -p "$port" "${user}@${host}" "$@"
}

# ปิดเครื่องเมื่อไม่ใช้ (ข้อมูลแอปใน ./data ไม่หาย)
stop_cloudphone() {
    _cloudphone_require_ssot || return 1
    echo "กำลังปิดเครื่อง CloudPhone (${NODE_CLOUDPHONE_INSTANCE_ID})..."
    _cloudphone_aws stop-instances --instance-ids "${NODE_CLOUDPHONE_INSTANCE_ID}" && \
        echo "ส่งคำสั่งปิดเครื่อง CloudPhone แล้ว"
}

start_cloudphone() {
    _cloudphone_require_ssot || return 1
    echo "กำลังเปิดเครื่อง CloudPhone (${NODE_CLOUDPHONE_INSTANCE_ID})..."
    _cloudphone_aws start-instances --instance-ids "${NODE_CLOUDPHONE_INSTANCE_ID}" && \
        echo "ส่งคำสั่งเปิดเครื่อง CloudPhone แล้ว (${NODE_CLOUDPHONE_UI_URL})"
}

restart_cloudphone() {
    _cloudphone_require_ssot || return 1
    echo "กำลังรีบูตเครื่อง CloudPhone (${NODE_CLOUDPHONE_INSTANCE_ID})..."
    _cloudphone_aws reboot-instances --instance-ids "${NODE_CLOUDPHONE_INSTANCE_ID}" && \
        echo "ส่งคำสั่งรีบูต CloudPhone แล้ว"
}

status_cloudphone() {
    _cloudphone_require_ssot || return 1
    local info
    info="$(_cloudphone_aws describe-instances \
        --instance-ids "${NODE_CLOUDPHONE_INSTANCE_ID}" \
        --query "Reservations[0].Instances[0].[State.Name,PublicIpAddress]" \
        --output text)" || return 1
    echo "Instance : ${NODE_CLOUDPHONE_INSTANCE_ID} (${NODE_CLOUDPHONE_REGION})"
    echo "State/IP : ${info}"
    echo "Tailscale: ${NODE_CLOUDPHONE_IP}"
    echo "UI URL   : ${NODE_CLOUDPHONE_UI_URL}"
}

open_cloudphone() {
    _cloudphone_require_ssot || return 1
    echo "เปิด ${NODE_CLOUDPHONE_UI_URL} ..."
    if command -v cmd.exe >/dev/null 2>&1; then
        cmd.exe /c start "" "${NODE_CLOUDPHONE_UI_URL}" >/dev/null 2>&1
    elif command -v xdg-open >/dev/null 2>&1; then
        xdg-open "${NODE_CLOUDPHONE_UI_URL}" >/dev/null 2>&1 &
    else
        echo "กรุณาเปิด URL นี้ใน browser: ${NODE_CLOUDPHONE_UI_URL}"
    fi
}

logs_cloudphone() {
    local svc="${1:-ws-scrcpy}"
    _cloudphone_ssh "cd ~/cloudphone && sudo docker compose logs --tail 50 -f ${svc}"
}

gsf_cloudphone() {
    echo "GSF Android ID (ใช้ลงทะเบียนกรณี Play Store แจ้ง uncertified):"
    _cloudphone_ssh "adb connect 127.0.0.1:5555 >/dev/null 2>&1; adb -s 127.0.0.1:5555 shell 'sqlite3 /data/data/com.google.android.gsf/databases/gservices.db \"select * from main where name = \\\"android_id\\\";\"'"
}

login_cloudphone() {
    _cloudphone_require_ssot || return 1
    aws login --profile "${NODE_CLOUDPHONE_PROFILE:-cloudphone}" --region "${NODE_CLOUDPHONE_REGION}"
}




cloudphone() {
    case "$1" in
        -s|--start|start)
            start_cloudphone
            ;;
        -sd|--shutdown|stop)
            stop_cloudphone
            ;;
        -r|--restart|restart)
            restart_cloudphone
            ;;
        -st|--status|status)
            status_cloudphone
            ;;
        open)
            open_cloudphone
            ;;
        ssh)
            shift
            _cloudphone_ssh "$@"
            ;;
        logs)
            logs_cloudphone "$2"
            ;;
        gsf)
            gsf_cloudphone
            ;;
        login)
            login_cloudphone
            ;;
        *)
            cat << 'EOF'
Usage: cloudphone <command>

  start   (-s, --start)       เปิด EC2 CloudPhone
  stop    (-sd, --shutdown)   ปิด EC2 CloudPhone (ประหยัดเครดิต)
  restart (-r, --restart)     รีบูต EC2 CloudPhone
  status  (-st, --status)     ดูสถานะ EC2, IP และ UI URL
  open                        เปิดหน้าจอ CloudPhone ใน browser
  ssh [cmd]                   SSH เข้าเครื่อง CloudPhone (ผ่าน Tailscale)
  logs [redroid|ws-scrcpy]    ดู log ของ container (default: ws-scrcpy)
  gsf                         ดึง GSF Android ID (กรณี Play Store uncertified)
  login                       ต่ออายุ AWS CLI login (profile cloudphone)
EOF
            ;;
    esac
}


device_resolve() {
    # Control node: only 'window' (GIT-BASH) has AWS credentials and cloudphone function
    # All other devices SSH to window to run cloudphone commands
    if [[ "${JOE_ENV:-}" == "GIT-BASH" ]]; then
        cloudphone "$@"
    else
        # Remote execution via SSH to git-bash (window control node)
        local remote_args=""
        if [ $# -gt 0 ]; then
            printf -v remote_args ' %q' "$@"
        fi
        # Use $HOME on remote host to avoid Windows path casing issues
        if [ $# -eq 0 ]; then
            ssh git-bash 'source "$HOME/projects/ssot/modules/personal/remote.sh" && cloudphone'
        else
            ssh git-bash "source \"\$HOME/projects/ssot/modules/personal/remote.sh\" && cloudphone $(printf '%q ' "$@")"
        fi
    fi
}

alias cph='device_resolve'
