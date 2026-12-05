#!/bin/bash

# --- Configuration ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$SCRIPT_DIR"
MODEL_URL="https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/kokoro-v1.0.onnx"
VOICES_URL="https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/voices-v1.0.bin"
# ---------------------

echo "🚀 Starting Kokoro TTS (2025) Setup..."

# 1. Check Python3
echo "🐍 Checking for Python 3..."
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is not installed!"
    echo "📥 Installing Python 3..."

    apt-get update
    apt-get install -y python3 python3-pip

    if [ $? -ne 0 ]; then
        echo "❌ Failed to install Python 3. Please install manually."
        exit 1
    fi
fi
echo "✅ Python 3 is available: $(python3 --version)"

# 2. Check and Install uv
echo "📦 Checking for uv package manager..."
if ! command -v uv &> /dev/null; then
    echo "⚠️  uv is not installed!"
    echo "📥 Installing uv from https://astral.sh/uv..."

    if command -v curl &> /dev/null; then
        curl -LsSf https://astral.sh/uv/install.sh | sh
    elif command -v wget &> /dev/null; then
        wget -qO- https://astral.sh/uv/install.sh | sh
    else
        echo "❌ Neither curl nor wget available. Cannot download uv installer."
        echo "   Please install curl or wget first."
        exit 1
    fi

    # Source the shell profile to make uv available in current session
    export PATH="$HOME/.local/bin:$PATH"

    if ! command -v uv &> /dev/null; then
        echo "❌ uv installation failed. Please check the output above."
        exit 1
    fi
fi
echo "✅ uv is available: $(uv --version)"

# 3. Check and Install System Dependencies
echo "📦 Checking system dependencies..."

REQUIRED_PACKAGES=("pulseaudio-utils" "wl-clipboard" "curl" "wget")
MISSING_PACKAGES=()

# Check if packages are installed
for pkg in "${REQUIRED_PACKAGES[@]}"; do
    if ! dpkg -l | grep -q "^ii  $pkg"; then
        MISSING_PACKAGES+=("$pkg")
    fi
done

# Install missing packages if any
if [ ${#MISSING_PACKAGES[@]} -gt 0 ]; then
    echo "⚠️  Missing packages: ${MISSING_PACKAGES[*]}"
    echo "📥 Installing missing packages..."

    apt-get update
    apt-get install -y "${MISSING_PACKAGES[@]}"

    if [ $? -ne 0 ]; then
        echo "❌ Failed to install packages. Please run as root or install manually:"
        echo "   apt-get install -y ${MISSING_PACKAGES[*]}"
        exit 1
    fi
    echo "✅ All required packages installed successfully!"
else
    echo "✅ All required system packages are already installed."
fi

# 2. Create Directory Structure
echo "📁 Creating installation directory at $INSTALL_DIR..."
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR" || exit

# 3. Initialize uv Project
echo "🐍 Initializing uv project with Python 3.13..."
if [ ! -f "pyproject.toml" ]; then
    uv init --python 3.13 --name kokoro-tts --no-readme
fi

# 4. Install Python Libraries
echo "📥 Installing Python dependencies from pyproject.toml..."
uv sync

# 5. Download Models
echo "⬇️ Downloading Kokoro v1.0 Model and Voices..."
if [ ! -s "kokoro-v1.0.onnx" ]; then
    echo "Downloading model (310MB)..."
    wget -q --show-progress "$MODEL_URL" -O kokoro-v1.0.onnx
else
    echo "✅ Model file already exists ($(du -h kokoro-v1.0.onnx | cut -f1))."
fi

if [ ! -s "voices-v1.0.bin" ]; then
    echo "Downloading voices..."
    wget -q --show-progress "$VOICES_URL" -O voices-v1.0.bin
else
    echo "✅ Voices file already exists ($(du -h voices-v1.0.bin | cut -f1))."
fi

# 6. Final Instructions
SHORTCUT_CMD="sh -c \"cd $INSTALL_DIR && wl-paste --primary | uv run -m kokoro_tts.cli\""

echo ""
echo "✅ Installation Complete!"
echo "-------------------------------------------------------"
echo "To create your keyboard shortcut in KDE Plasma:"
echo "1. Go to System Settings > Shortcuts > Add New > Command"
echo "2. Name: Read Selection (Kokoro)"
echo "3. Command: Copy the line below exactly:"
echo ""
echo "$SHORTCUT_CMD"
echo ""
echo "-------------------------------------------------------"
echo "🎉 Tip: To test it now, copy some text and run:"
echo "   cd $INSTALL_DIR && echo \"Kokoro installation is successful.\" | uv run -m kokoro_tts.cli"
