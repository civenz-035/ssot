#!/bin/bash
# ============================================================
# Install bedrock-cli on any device for remote AI access
# ============================================================
# This installs bedrock-cli locally so you can use AI from dice-lab
# without SSH-ing into the server
# ============================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SSOT="${SSOT:-$HOME/ssot}"

echo "🧠 Installing Bedrock CLI (Universal AI Client)"
echo "================================================"
echo ""
echo "This will enable:"
echo "  ai 'Hello'                    → Chat via dice-lab proxy"
echo "  ai deepseek 'Explain this'    → Use specific model"
echo "  ai kimi 'Write code'          → Kimi model"
echo ""

# Source file
BEDROCK_CLI_SOURCE="${SCRIPT_DIR}/bedrock-cli.sh"
if [[ ! -f "$BEDROCK_CLI_SOURCE" ]]; then
    echo "❌ bedrock-cli.sh not found at: $BEDROCK_CLI_SOURCE"
    echo "Please ensure SSOT is cloned properly."
    exit 1
fi

# Create local bin if not exists
mkdir -p "$HOME/.local/bin"

# Install bedrock-cli locally (copy, don't symlink for portability)
cp "$BEDROCK_CLI_SOURCE" "$HOME/.local/bin/bedrock-cli"
chmod +x "$HOME/.local/bin/bedrock-cli"
echo "✅ Installed: ~/.local/bin/bedrock-cli"

# Create 'ai' alias/shortcut
cat > "$HOME/.local/bin/ai" << 'EOF'
#!/bin/bash
# AI command shortcut for bedrock-cli
exec bedrock-cli "$@"
EOF
chmod +x "$HOME/.local/bin/ai"
echo "✅ Installed: ~/.local/bin/ai"

# Add to PATH if needed
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo ""
    echo "⚠️  ~/.local/bin not in PATH"
    echo "Add this to your ~/.bashrc:"
    echo '  export PATH="$HOME/.local/bin:$PATH"'
fi

echo ""
echo "🎉 Installation complete!"
echo ""
echo "Try these commands:"
echo "  ai 'Hello, how are you?'"
echo "  ai deepseek 'Explain quantum computing'"
echo "  ai qwen 'Review this code' < myfile.py"
echo "  ai --help"
echo ""
echo "Available models: deepseek, qwen, kimi, claude, mistral, gemma, grok, ..."
echo "The AI proxy runs on dice-lab (100.119.5.0:4098)"
echo ""
