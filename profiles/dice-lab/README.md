# 🎲 DICE-LAB Profile

Ubuntu Server Profile สำหรับ AWS Lightsail (รัน 24/7)

## Projects on this server

- `~/bedrock-mantle-proxy` - Bedrock proxy service
- `~/whatsapp-gateway` - WhatsApp gateway service  
- `~/simulator/dice-dashboard` - Dice dashboard

## Install on dice-lab

```bash
# Clone SSOT
git clone https://github.com/civenz-035/ssot.git ~/ssot

# Install profile
bash ~/ssot/bootstrap/install.sh dice-lab

# OR run local installer
bash ~/ssot/profiles/dice-lab/install.sh

# Reload
source ~/.bashrc
```

## Quick Commands

### Project Navigation
```bash
bed          # cd ~/bedrock-mantle-proxy
wa           # cd ~/whatsapp-gateway
dice         # cd ~/simulator/dice-dashboard
sim          # cd ~/simulator
```

### Check Status
```bash
pstatus      # ดูสถานะทุก project
```

### Docker
```bash
dps          # Docker ps (formatted)
dlog         # Docker logs -f
dstats       # Docker stats
```

### PM2 (Node.js)
```bash
pml          # PM2 list
pmlog        # PM2 logs
pmrestart    # PM2 restart
```

### System
```bash
mem          # Memory usage
disk         # Disk usage
cpu          # CPU usage
update       # apt update && upgrade
myip         # Show public IP
```

## Mode

Auto-set to **minimal** mode:
- ⚡ เร็วที่สุด
- ❌ ไม่มี banner น่ารัก (server เงียบๆ)
- ❌ ไม่มี ble.sh
- ❌ ไม่มี fancy completion
- ✅ Lazy modules (โหลดเมื่อใช้)

## SSH Config (on local machine)

```
Host dice-lab
    HostName dice-lab
    User ubuntu
    Port 22
    IdentityFile ~/.ssh/id_ed25519_node
```

Then: `ssh dice-lab`
