# MSYS2 Profile for SSOT

## ทำให้เครื่องอื่นใช้งานได้

### 1. ติดตั้ง (Run บนเครื่องใหม่)

```bash
cd ~/ssot/profiles/msys2
bash install.sh
```

นี่จะสร้าง symlink:
- `~/.bashrc` → `~/ssot/profiles/msys2/.bashrc`
- `~/.bash_profile` → `~/ssot/profiles/msys2/.bash_profile`

### 2. โครงสร้างไฟล์

```
~/ssot/profiles/msys2/
├── .bashrc          # Main config (sources _common/bashrc.sh)
├── .bash_profile    # Auto-sources .bashrc
├── banner.sh        # 🎨 Cute banner & status display
├── install.sh       # Setup symlinks
└── README.md        # This file
```

### 3. Mode System

| Mode | Icon | Speed | Features |
|------|------|-------|----------|
| minimal | 🚀 | 0.3s | Basic only |
| standard | ⚡ | 0.3s | + Tab completion |
| full | 🌟 | 2-3s | + Fancy autocomplete |

### 4. Commands

```bash
min          # 🚀 Switch to minimal mode
std          # ⚡ Switch to standard mode
full         # 🌟 Switch to full mode
ble          # Enable ble.sh autocomplete
cup          # Show banner
mode         # Check current mode
ssot-help    # Show help
```

### 5. แชร์ให้เครื่องอื่น

1. Push `~/ssot` ไป GitHub
2. Clone บนเครื่องใหม่
3. Run `bash ~/ssot/profiles/msys2/install.sh`
4. Done! 🎉
