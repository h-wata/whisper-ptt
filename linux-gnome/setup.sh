#!/bin/bash
#
# setup.sh
# Setup script for GNOME keyboard shortcuts
#
# This script helps configure GNOME keyboard shortcuts for whisper-ptt.
# It provides instructions for setting up Push-to-Talk keybindings.
#

set -e

echo "========================================="
echo "whisper-ptt GNOME Setup"
echo "========================================="
echo ""

# Get the project directory (resolve symlinks)
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Check if scripts are already symlinked
if [ -f "$HOME/.local/bin/whisper-ptt-toggle.sh" ]; then
    TOGGLE_SCRIPT="$HOME/.local/bin/whisper-ptt-toggle.sh"
    echo "Found existing scripts in ~/.local/bin/"
else
    TOGGLE_SCRIPT="$SCRIPT_DIR/whisper-ptt-toggle.sh"
    echo "Warning: Scripts not found in ~/.local/bin/"
    echo "Please run the installation steps from README.md first."
    echo ""
fi

echo "To set up Push-to-Talk keybindings in GNOME:"
echo ""
echo "1. Open GNOME Settings:"
echo "   gnome-control-center keyboard"
echo ""
echo "2. Scroll down and click '+ Add Custom Shortcut'"
echo ""
echo "3. Create a shortcut:"
echo ""
echo "   - Name: Voice PTT Toggle"
echo "   - Command: $TOGGLE_SCRIPT"
echo "   - Shortcut: Press your desired PTT key (e.g., Super+S)"
echo ""
echo "4. Test the setup:"
echo "   - Press your PTT key to START recording"
echo "   - Speak into your microphone"
echo "   - Press the SAME key again to STOP and transcribe"
echo "   - Text should appear in the active window"
echo ""
echo "Note: This is a toggle mode - one press to start, another to stop."
echo ""
echo "========================================="
echo ""

# Offer to open GNOME settings
read -p "Open GNOME Settings now? (y/n) " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    gnome-control-center keyboard &
    echo "GNOME Settings opened."
fi

echo ""
echo "Setup instructions complete!"
