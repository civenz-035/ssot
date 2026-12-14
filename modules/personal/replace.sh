#!/usr/bin/env bash
# ------------------------------------------------------------
# File: replace.sh
# ------------------------------------------------------------

# 1. ค้นหารายชื่อไฟล์ที่มีคำที่ต้องการ (คล้ายต้นแบบของคุณโจ)
# วิธีใช้: search_ [โฟลเดอร์] "คำที่ต้องการค้นหา"
# 1. search_ แบบแสดงรายชื่อไฟล์ + สรุปจำนวนไฟล์ตอนท้าย
search_() {
    if [ $# -eq 0 ]; then
        echo "Usage: search_ [dir] <pattern>"
        return 1
    fi
    local dir="."
    if [ $# -gt 1 ]; then
        dir="$1"
        shift 1
    fi

    local files
    files=$(grep -rlF --exclude-dir={.git,.venv,node_modules,__pycache__} "$*" "$dir")

    if [ -z "$files" ]; then
        echo "❌ ไม่พบไฟล์ที่มีข้อความ: $*"
        return 0
    fi

    # แสดงรายชื่อไฟล์
    echo "$files"
    
    # นับจำนวนบรรทัด (จำนวนไฟล์)
    local count
    count=$(echo "$files" | wc -l)
    echo "----------------------------------------"
    echo "📊 พบทั้งหมด: $count ไฟล์"
}


# 2. ดู Preview บรรทัดที่จะถูกแก้ไขพร้อมเลขบรรทัดและสีไฮไลต์
# วิธีใช้: preview_ [โฟลเดอร์] "คำที่ต้องการค้นหา"
preview_() {
    if [ $# -eq 0 ]; then
        echo "Usage: preview_ [dir] <pattern>"
        return 1
    fi
    local dir="."
    if [ $# -gt 1 ]; then
        dir="$1"
        shift 1
    fi
    grep -rnF --color=always --exclude-dir={.git,.venv,node_modules,__pycache__} "$*" "$dir"
}

# 3. ค้นหาและแทนที่ (Show Preview ก่อน + ถามยืนยันก่อนแก้จริง)
# วิธีใช้: replace_ [โฟลเดอร์] "คำเดิม" "คำใหม่"
replace_() {
    local dir="."
    if [ $# -eq 3 ]; then
        dir="$1"
        shift 1
    fi
    local search="$1"
    local replace="$2"

    if [ -z "$search" ]; then
        echo "Usage: replace_ [dir] <search_text> <replace_text>"
        return 1
    fi

    echo "🔍 ไฟล์ที่จะถูกแก้ไขใน '$dir':"
    local files
    files=$(grep -rlF --exclude-dir={.git,.venv,node_modules,__pycache__} "$search" "$dir")

    if [ -z "$files" ]; then
        echo "❌ ไม่พบไฟล์ที่มีข้อความ: $search"
        return 0
    fi

    echo "$files"
    echo "----------------------------------------"
    read -r -p "⚠️ ต้องการแทนที่ '$search' -> '$replace' ในไฟล์ข้างต้นหรือไม่? [y/N]: " confirm

    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        # ใช้ perl + ENVIRON เพื่อไม่ให้ติดปัญหาอักขระพิเศษ مثل $, /, "
        SEARCH_STR="$search" REPLACE_STR="$replace" \
        grep -rlZF --exclude-dir={.git,.venv,node_modules,__pycache__} "$search" "$dir" \
        | xargs -0 perl -pi -e 's/\Q$ENV{SEARCH_STR}\E/$ENV{REPLACE_STR}/g'
        echo "✅ แทนที่ข้อความเรียบร้อยแล้ว!"
    else
        echo "🚫 ยกเลิกการแก้ไข"
    fi
}



