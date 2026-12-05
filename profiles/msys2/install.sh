#!/bin/bash
# ============================================================
# SSOT MSYS2 Profile - Cross-Platform Installer
# ============================================================
# Auto-detect platform and use appropriate method
# Windows: Fall back to PowerShell
# Unix: Use symlinks directly
# ============================================================

set -e

echo "🚀 SSOT MSYS2 Profile Installer"
echo "================================"
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SSOT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Detect OS
IS_WINDOWS=false
if [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "win32" ]]; then
    IS_WINDOWS=true
fi

# Windows: Use PowerShell instead
if [[ "$IS_WINDOWS" == true ]]; then
    echo "⚠️  Windows detected!"
    echo "   bash 'ln -s' doesn't create real symlinks on Windows."
    echo "   Redirecting to PowerShell installer..."
    echo ""
    
    # Check if PowerShell script exists
    PS_SCRIPT="$SCRIPT_DIR/install.ps1"
    if [[ -f "$PS_SCRIPT" ]]; then
        echo "Please run this command in CMD/PowerShell:"
        echo ""
        echo "   INSTALL.bat"
        echo ""
        echo "Or manually:"
        echo "   powershell -ExecutionPolicy Bypass -File \"$PS_SCRIPT\""
        echo ""
        exit 0
    else
        echo "❌ PowerShell installer not found: $PS_SCRIPT"
        exit 1
    fi
fi

# ========== Unix/Linux/macOS Installation ==========
echo "✓ Unix system detected"
echo "   SSOT: $SSOT_ROOT"
echo ""

# Backup function
backup_file() {
    local file="$1"
    if [[ -f "$file" && ! -L "$file" ]]; then
        local backup="${file}.backup-$(date +%Y%m%d-%H%M%S)"
        cp "$file" "$backup"
        echo "💾 Backed up: $(basename "$file")"
    elif [[ -L "$file" ]]; then
        echo "♻️  Removing old link: $(basename "$file")"
        rm "$file"
    fi
}

# Create symlink function
create_link() {
    local src="$1"
    local dest="$2"
    local name="$3"
    
    ln -sf "$src" "$dest"
    echo "✅ Symlinked: $name"
}

# Backup existing
backup_file "$HOME/.bashrc"
backup_file "$HOME/.bash_profile"

# Create symlinks
create_link "$SCRIPT_DIR/.bashrc" "$HOME/.bashrc" ".bashrc"
create_link "$SCRIPT_DIR/.bash_profile" "$HOME/.bash_profile" ".bash_profile"

echo ""
echo "🎉 Installation complete!"
echo ""
echo "Next steps:"
echo "  1. Open new MSYS2 terminal"
echo "  2. Run: ssot-help"
echo "  3. Try: min, std, or full"
echo ""
