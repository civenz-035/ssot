# 🚀 SSOT Installation Guide

## Quick Start (One Command)

### 1. Clone Repository

```bash
git clone https://github.com/civenz-035/ssot.git ~/ssot
```

### 2. Run Installer

```bash
bash ~/ssot/bootstrap/install.sh <device>
```

**Available devices:**

| Device | Command | Best For |
|--------|---------|----------|
| MSYS2 | `bash ~/ssot/bootstrap/install.sh MSYS2` | Windows Terminal (Recommended) |
| Git Bash | `bash ~/ssot/bootstrap/install.sh git-bash` | Git for Windows |
| WSL | `bash ~/ssot/bootstrap/install.sh wsl` | Windows Subsystem Linux |
| WSL2 | `bash ~/ssot/bootstrap/install.sh wsl2` | WSL version 2 |
| Termux | `bash ~/ssot/bootstrap/install.sh termux` | Android phone |
| MuMu | `bash ~/ssot/bootstrap/install.sh mumu` | Android emulator |
| Oppo | `bash ~/ssot/bootstrap/install.sh oppo` | Oppo phone |
| Acodex | `bash ~/ssot/bootstrap/install.sh acodex` | Alpine Linux |

### 3. Done! 🎉

Open new terminal → เจอ Cute Banner พร้อมใช้งาน!

---

## Features

### 🎨 Cute Banner + Status Display
```
    ╭──────────────────────────────╮
    │ 🪟⚡  Cupid SSOT STD Mode    │
    │ Startup: 0.3s | MSYS2        │
    ╰──────────────────────────────╯

┌─ Current Status ───────────────────┐
│  Mode:      standard               │
│  BLE.sh:    ❌  (run: blesh)       │
│  Tab Comp:  ✅  (Tab = complete)   │
│  Modules:   ⚡  (lazy loaded)      │
└────────────────────────────────────┘

╭── Quick Mode Switch ───────────────╮
│  🚀  min    Fastest (basic only)   │
│  ⚡  std    Balanced + Tab comp    │
│  🌟  full   All features           │
╰────────────────────────────────────╯
```

### ⚡ 3 Modes

| Mode | Speed | Features | Command |
|------|-------|----------|---------|
| **minimal** | 0.3s | Basic only | `min` |
| **standard** ⭐ | 0.3s | + Tab completion | `std` |
| **full** | 2-3s | + Fancy autocomplete | `full` |

### 🎯 Lazy Loaded Commands

```bash
# Load only when first used:
gt, wtf, project        # dev/ folder
backup, clean, tools    # system/ folder  
jf, js, video_cut       # personal/ folder
fm                      # file-manager (bash-manager.sh)
```

---

## Universal Commands (All Devices)

```bash
min          # Switch to minimal mode 🚀
std          # Switch to standard mode ⚡
full         # Switch to full mode 🌟
blesh        # Enable fancy autocomplete
ssot-help    # Show all commands
ssot_status  # Check current config
```

---

## Windows Users (MSYS2 Recommended)

### Why MSYS2 over Git Bash?
- ✅ เร็วกว่า (0.3s vs 60s!)
- ✅ ไม่ติด GPG key generation ซ้ำซาก
- ✅ Native Windows Terminal integration

### Install MSYS2
1. ติดตั้ง MSYS2 จาก [msys2.org](https://www.msys2.org/)
2. เปิด MSYS2 terminal
3. รัน:
   ```bash
   git clone https://github.com/civenz-035/ssot.git ~/ssot
   bash ~/ssot/bootstrap/install.sh MSYS2
   ```
4. เปิด Windows Terminal → Settings → Add MSYS2 profile

---

## Troubleshooting

### Git Bash ช้า/ค้าง?
```bash
# ใช้ MSYS2 แทน - เร็วกว่ามาก!
bash ~/ssot/bootstrap/install.sh MSYS2
```

### ต้องการ symlink จริงบน Windows?
```bash
# Run as Administrator หรือ Enable Developer Mode
# หรือใช้ Copy mode (default แล้วทำงานได้ปกติ)
```

### Re-install / Update
```bash
cd ~/ssot
git pull
bash ~/ssot/bootstrap/install.sh <device>
```

---

Made with 💘 by Cupid for P' Joe
