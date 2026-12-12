#!/usr/bin/env bash
# ============================================================
# system-helper.sh — beginner-friendly system and process tools
# Loaded automatically by the SSOT module loader.
# ============================================================

_sys_help() {
  cat <<'EOF'
sys — ตัวช่วยดูแลระบบแบบง่าย

คำสั่ง:
  sys status              ดูเวลาเปิดเครื่องและพื้นที่ดิสก์
  sys ps [คำค้น]          ดูโปรเซสที่กำลังทำงาน (ใส่คำค้นได้)
  sys check <PID|คำค้น>   ตรวจสอบโปรเซสหรือเลข PID
  sys kill <PID>          ขอปิดโปรเซสตาม PID (ถามยืนยันก่อน)
  sys node <ชื่อ|all>     ตรวจการเชื่อมต่อ node เช่น sys node all
  sys help                แสดงวิธีใช้

ตัวอย่าง:
  sys ps
  sys ps ssh
  sys check 1234
  sys kill 1234
EOF
}

_sys_is_windows_shell() {
  case "$(uname -s 2>/dev/null)" in
    MINGW*|MSYS*|CYGWIN*) return 0 ;;
    *) return 1 ;;
  esac
}

_sys_ps_all() {
  # procps (Linux/Android/WSL), BSD ps (macOS), then basic POSIX ps.
  if ps -eo pid=,comm=,args= >/dev/null 2>&1; then
    ps -eo pid=,comm=,args= 2>/dev/null
  elif ps -A -o pid=,comm=,args= >/dev/null 2>&1; then
    ps -A -o pid=,comm=,args= 2>/dev/null
  else
    ps -ef 2>/dev/null
  fi
}

_sys_process_list() {
  local query="${1:-}"
  if _sys_is_windows_shell && command -v tasklist.exe >/dev/null 2>&1; then
    if [[ -n "$query" ]]; then
      tasklist.exe 2>/dev/null | awk -v q="$query" 'index(tolower($0),tolower(q)) { print; found=1 } END { if (!found) print "ไม่พบโปรเซสที่ตรงกับ: " q }'
    else
      tasklist.exe 2>/dev/null
      printf '\nใส่คำค้นเพื่อกรองรายการ เช่น sys ps chrome\n'
    fi
    return
  fi
  if ! command -v ps >/dev/null 2>&1; then
    printf 'ไม่พบคำสั่ง ps ในระบบนี้\n' >&2
    return 1
  fi

  if [[ -n "$query" ]]; then
    _sys_ps_all | awk -v q="$query" '
      BEGIN { found=0 }
      index(tolower($0), tolower(q)) { print; found=1 }
      END { if (!found) print "ไม่พบโปรเซสที่ตรงกับ: " q }
    '
  else
    printf '%-8s %-20s %s\n' 'PID' 'ชื่อ' 'คำสั่ง'
    _sys_ps_all | awk 'NR <= 20 { print }'
    printf '\nแสดงสูงสุด 20 รายการ; ใช้ sys ps <คำค้น> เพื่อค้นหา\n'
  fi
}

_sys_process_check() {
  local target="${1:-}"
  [[ -n "$target" ]] || { printf 'วิธีใช้: sys check <PID|คำค้น>\n'; return 2; }

  if [[ "$target" =~ ^[0-9]+$ ]]; then
    if _sys_is_windows_shell && command -v tasklist.exe >/dev/null 2>&1; then
      tasklist.exe /FI "PID eq $target" 2>/dev/null | awk -v pid="$target" 'index($0,pid) { print; found=1 } END { if (!found) { print "ไม่พบ PID นี้ หรือโปรเซสปิดไปแล้ว"; exit 1 } }'
    else
      _sys_ps_all | awk -v pid="$target" '$1 == pid { found=1; print } END { if (!found) { print "ไม่พบ PID นี้ หรือโปรเซสปิดไปแล้ว"; exit 1 } }'
    fi
  else
    _sys_process_list "$target"
  fi
}

_sys_process_kill() {
  local pid="${1:-}" details answer
  [[ "$pid" =~ ^[0-9]+$ ]] || { printf 'วิธีใช้: sys kill <PID>  (ดู PID ด้วย sys ps)\n'; return 2; }
  [[ "$pid" != "$$" && "$pid" != "1" ]] || { printf 'ไม่อนุญาตให้ปิดโปรเซสสำคัญนี้\n'; return 1; }

  if _sys_is_windows_shell && command -v tasklist.exe >/dev/null 2>&1; then
    details=$(tasklist.exe /FI "PID eq $pid" 2>/dev/null | awk -v pid="$pid" 'index($0,pid)') || true
  else
    details=$(_sys_ps_all | awk -v pid="$pid" '$1 == pid') || true
  fi
  [[ -n "$details" ]] || { printf 'ไม่พบ PID %s หรือโปรเซสปิดไปแล้ว\n' "$pid"; return 1; }
  printf 'กำลังจะขอปิดโปรเซสนี้:\n  %s\n' "$details"
  printf 'ยืนยันหรือไม่? [y/N] '
  read -r answer
  [[ "$answer" =~ ^[Yy]$ ]] || { printf 'ยกเลิกแล้ว ไม่มีการเปลี่ยนแปลง\n'; return 0; }

  if _sys_is_windows_shell && command -v taskkill.exe >/dev/null 2>&1; then
    if taskkill.exe /PID "$pid" /T >/dev/null 2>&1; then
      printf 'ส่งคำสั่งปิดแบบปกติให้ PID %s แล้ว\n' "$pid"
    else
      printf 'ปิด PID %s ไม่สำเร็จ (อาจไม่มีสิทธิ์ หรือโปรเซสปิดไปแล้ว)\n' "$pid"
      return 1
    fi
  elif kill -TERM "$pid" 2>/dev/null; then
    printf 'ส่งคำสั่งปิดแบบปกติให้ PID %s แล้ว\n' "$pid"
  else
    printf 'ปิด PID %s ไม่สำเร็จ (อาจไม่มีสิทธิ์ หรือโปรเซสปิดไปแล้ว)\n' "$pid"
    return 1
  fi
}

sys() {
  local action="${1:-help}"
  [[ $# -gt 0 ]] && shift
  case "$action" in
    help|-h|--help) _sys_help ;;
    ps|process|processes) _sys_process_list "${1:-}" ;;
    check|status-process) _sys_process_check "${1:-}" ;;
    kill|stop) _sys_process_kill "${1:-}" ;;
    status)
      printf '%s\n' 'สถานะระบบ'
      if command -v uptime >/dev/null 2>&1; then uptime; else printf 'ไม่มีข้อมูล uptime\n'; fi
      if command -v df >/dev/null 2>&1; then df -h 2>/dev/null | awk 'NR <= 8'; else printf 'ไม่มีข้อมูลพื้นที่ดิสก์\n'; fi
      ;;
    node)
      if declare -F fm_check >/dev/null 2>&1; then
        fm_check "${1:-}"
      elif declare -F ssot_node_names >/dev/null 2>&1; then
        fm_check "${1:-}"
      else
        printf 'ตัวตรวจ node ยังไม่พร้อม ใช้ fn check <ชื่อ|all> ได้หลังโหลด file manager\n' >&2
        return 1
      fi
      ;;
    *) printf 'ไม่รู้จักคำสั่ง: %s\n\n' "$action"; _sys_help; return 2 ;;
  esac
}
