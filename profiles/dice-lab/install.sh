#!/bin/bash
# ============================================================
# Install DICE-LAB Profile on Ubuntu Server
# ============================================================
# Run on dice-lab server after cloning ssot
# ============================================================

set -e

SSOT="${SSOT:-$HOME/projects/ssot}"
PROFILE_DIR="$SSOT/profiles/dice-lab"

echo "🎲 Installing DICE-LAB profile..."
echo "   SSOT: $SSOT"
echo ""

# Backup existing
backup_file() {
    local file="$1"
    if [[ -f "$file" && ! -L "$file" ]]; then
        local backup="${file}.backup-$(date +%Y%m%d-%H%M%S)"
        cp "$file" "$backup"
        echo "💾 Backed up: $(basename "$file")"
    elif [[ -L "$file" ]]; then
        rm "$file"
        echo "♻️  Removed old symlink: $(basename "$file")"
    fi
}

# Create symlink (or copy if symlink fails)
link_file() {
    local src="$1"
    local dest="$2"
    
    if ln -sf "$src" "$dest" 2>/dev/null; then
        echo "✅ Linked: $(basename "$dest")"
    else
        cp -f "$src" "$dest"
        echo "✅ Copied: $(basename "$dest")"
    fi
}

# Backup
backup_file "$HOME/.bashrc"
backup_file "$HOME/.bash_profile"

# Install profile
link_file "$PROFILE_DIR/.bashrc" "$HOME/.bashrc"
link_file "$PROFILE_DIR/.bash_profile" "$HOME/.bash_profile"

echo ""
echo "🎉 DICE-LAB profile installed!"
echo ""
echo "Next steps:"
echo "  1. Run: source ~/.bashrc"
echo "  2. Try: pstatus"
echo "  3. Try: bed | wa | dice"
echo ""
