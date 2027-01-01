#!/usr/bin/env bash
# ============================================================
# 🔗 mesh-regen.sh — SSOT Lightweight SSH Mesh Config Generator
# ============================================================
# Purpose: Regenerate ~/.ssh/config mesh block ONLY.
#          No ssh-agent, no clipboard, no key generation —
#          safe to run anywhere, never hangs.
#
# Why separate from ssh_audit.sh --fix:
#   ssh_audit --fix does permissions + keys + agent + clipboard
#   which can hang on WSL (clip.exe / ssh-add prompts).
#   This script does ONE thing: write the mesh block.
#
# Usage:
#   bash bootstrap/scripts/mesh-regen.sh              # MagicDNS hostnames
#   bash bootstrap/scripts/mesh-regen.sh --localhost-wsl
#       # window (mirrored netns): wsl/wsl2 via 127.0.0.1
#       # (MagicDNS TCP via DERP times out from Windows host,
#       #  but mirrored localhost:2222/2223 works)
#
# Ports come from bootstrap/nodes/*.node.env
#   (wsl=2222, wsl2=2223 after 2026-09-15 separation).
# ============================================================
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SSOT="${SSOT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
export SSOT

LOCALHOST_WSL=false
[[ "${1:-}" == "--localhost-wsl" ]] && LOCALHOST_WSL=true

# ── Load node registry (best-effort, defaults if missing) ──
if [[ -f "$SSOT/bootstrap/nodes/loader.sh" ]]; then
    # shellcheck source=/dev/null
    source "$SSOT/bootstrap/nodes/loader.sh" 2>/dev/null || true
fi

# Defaults (mirror ssh_audit.sh fallbacks + separated ports)
NODE_WSL_HOST="${NODE_WSL_HOST:-wsl}"
NODE_WSL_USER="${NODE_WSL_USER:-usercivenz}"
NODE_WSL_PORT="${NODE_WSL_PORT:-2222}"
NODE_WSL2_HOST="${NODE_WSL2_HOST:-wsl2}"
NODE_WSL2_USER="${NODE_WSL2_USER:-joez}"
NODE_WSL2_PORT="${NODE_WSL2_PORT:-2223}"
NODE_OPPO_HOST="${NODE_OPPO_HOST:-oppo}"
NODE_OPPO_USER="${NODE_OPPO_USER:-u0_a88}"
NODE_OPPO_PORT="${NODE_OPPO_PORT:-8023}"
NODE_REDMI_HOST="${NODE_REDMI_HOST:-redmi}"
NODE_REDMI_USER="${NODE_REDMI_USER:-u0_a0}"
NODE_REDMI_PORT="${NODE_REDMI_PORT:-8024}"
NODE_MUMU_HOST="${NODE_MUMU_HOST:-mumu}"
NODE_MUMU_USER="${NODE_MUMU_USER:-u0_a62}"
NODE_MUMU_PORT="${NODE_MUMU_PORT:-8020}"
NODE_TERMUX_HOST="${NODE_TERMUX_HOST:-termux}"
NODE_TERMUX_USER="${NODE_TERMUX_USER:-u0_a331}"
NODE_TERMUX_PORT="${NODE_TERMUX_PORT:-8022}"
NODE_ACODEX_HOST="${NODE_ACODEX_HOST:-termux}"
NODE_ACODEX_USER="${NODE_ACODEX_USER:-root}"
NODE_ACODEX_PORT="${NODE_ACODEX_PORT:-8021}"
NODE_WIN_HOST="${NODE_WIN_HOST:-window}"
NODE_WIN_USER="${NODE_WIN_USER:-User}"
NODE_WIN_PORT="${NODE_WIN_PORT:-22}"

# Detect if running inside WSL or if mirrored localhost routing requested
CURRENT_IS_WSL=false
if grep -qi microsoft /proc/version 2>/dev/null; then
    CURRENT_IS_WSL=true
fi

# window / wsl (mirrored): route via localhost 127.0.0.1
WSL_HOST_OUT="$NODE_WSL_HOST"
WSL2_HOST_OUT="$NODE_WSL2_HOST"
WIN_HOST_OUT="$NODE_WIN_HOST"

if [[ "$LOCALHOST_WSL" == "true" ]] || [[ "$CURRENT_IS_WSL" == "true" ]]; then
    WSL_HOST_OUT="127.0.0.1"
    WSL2_HOST_OUT="127.0.0.1"
    WIN_HOST_OUT="127.0.0.1"
fi

SSH_DIR="$HOME/.ssh"
CONFIG_FILE="$SSH_DIR/config"
mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"
touch "$CONFIG_FILE"
[[ -f "$CONFIG_FILE" ]] && cp "$CONFIG_FILE" "${CONFIG_FILE}.bak.$(date +%Y%m%d_%H%M%S)"

_KEX="curve25519-sha256,curve25519-sha256@libssh.org,diffie-hellman-group14-sha256,diffie-hellman-group16-sha512,diffie-hellman-group18-sha512,ecdh-sha2-nistp256,ecdh-sha2-nistp384,ecdh-sha2-nistp521"
_HKA="ssh-ed25519,ssh-ed25519-cert-v01@openssh.com,rsa-sha2-512,rsa-sha2-256,ssh-rsa,ecdsa-sha2-nistp256,ecdsa-sha2-nistp384,ecdsa-sha2-nistp521"
_PKA="ssh-ed25519,rsa-sha2-512,rsa-sha2-256,ssh-rsa"
_CIPHERS="chacha20-poly1305@openssh.com,aes128-gcm@openssh.com,aes256-gcm@openssh.com,aes128-ctr,aes192-ctr,aes256-ctr"
_MACS="hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com,umac-128-etm@openssh.com,hmac-sha2-512,hmac-sha2-256"

entry() {
    local alias="$1" hostname="$2" user="$3" port="$4"
    echo "Host $alias"
    echo "    HostName $hostname"
    [[ -n "$user" ]] && echo "    User $user"
    cat <<EOF
    Port $port
    IdentityFile ~/.ssh/id_ed25519_node
    IdentitiesOnly yes
    ServerAliveInterval 30
    ServerAliveCountMax 3
    ConnectTimeout 5
    PreferredAuthentications publickey

EOF
}

# Build the mesh block to a temp file first, then merge:
#   - markers present → replace block in place (user content outside preserved)
#   - markers absent  → append block (never wipe existing user config)
_BLOCK_TMP="$(mktemp)"
{
    echo "# >>> JOE_SSOT_MESH_START >>>"
    echo "# SSOT Mesh — Multi-Node Topology"
    echo "# Managed by bootstrap/scripts/mesh-regen.sh"
    echo "# Generated: $(date +'%Y-%m-%d %H:%M:%S')"
    echo ""
    echo "# Global Modern Cryptography Settings"
    echo "Host *"
    echo "    KexAlgorithms ${_KEX}"
    echo "    HostKeyAlgorithms ${_HKA}"
    echo "    PubkeyAcceptedAlgorithms ${_PKA}"
    echo "    Ciphers ${_CIPHERS}"
    echo "    MACs ${_MACS}"
    echo ""
    # ทุก node ที่ลงทะเบียน (bootstrap/nodes/*.node.env) — ไม่ hardcode
    for _nf in "$SSOT"/bootstrap/nodes/*.node.env; do
        [[ -f "$_nf" ]] || continue
        _nn="${_nf##*/}"; _nn="${_nn%.node.env}"
        _nn="$(printf '%s' "$_nn" | tr '[:upper:]' '[:lower:]')"   # ssh alias = lowercase
        _up="$(printf '%s' "$_nn" | tr '[:lower:]-' '[:upper:]_')"
        # window.node.env ใช้พรีฟิกซ์ legacy NODE_WIN_*
        if [[ "$_up" == "WINDOW" && -z "${NODE_WINDOW_HOST:-}" ]]; then
            _up="WIN"
        fi
        eval "_nh=\"\${NODE_${_up}_HOST:-\${NODE_${_up}_IP:-}}\""
        eval "_nu=\"\${NODE_${_up}_USER:-}\""
        eval "_np=\"\${NODE_${_up}_PORT:-22}\""
        [[ -z "$_nh" ]] && continue
        case "$_nn" in
            wsl|wsl2)
                if [[ "$LOCALHOST_WSL" == "true" ]] || [[ "$CURRENT_IS_WSL" == "true" ]]; then
                    _nh="127.0.0.1"
                fi
                ;;
            window|git-bash|msys2|linux)
                [[ "$LOCALHOST_WSL" == "true" ]] && _nh="127.0.0.1"
                ;;
        esac
        entry "$_nn" "$_nh" "$_nu" "$_np"
    done
    echo "# <<< JOE_SSOT_MESH_END <<<"
} > "$_BLOCK_TMP"

if grep -q "JOE_SSOT_MESH_START" "$CONFIG_FILE" 2>/dev/null; then
    _OUT_TMP="$(mktemp)"
    awk -v block="$_BLOCK_TMP" '
        /JOE_SSOT_MESH_START/ { while ((getline line < block) > 0) print line; close(block); skip=1; next }
        /JOE_SSOT_MESH_END/ { skip=0; next }
        !skip { print }
    ' "$CONFIG_FILE" > "$_OUT_TMP"
    cat "$_OUT_TMP" > "$CONFIG_FILE"
    rm -f "$_OUT_TMP"
else
    [[ -s "$CONFIG_FILE" ]] && printf '\n' >> "$CONFIG_FILE"
    cat "$_BLOCK_TMP" >> "$CONFIG_FILE"
fi
rm -f "$_BLOCK_TMP"

chmod 600 "$CONFIG_FILE"
echo "mesh-regen: wrote $CONFIG_FILE (localhost-wsl=$LOCALHOST_WSL)"
grep -E "^Host |HostName |    Port " "$CONFIG_FILE"