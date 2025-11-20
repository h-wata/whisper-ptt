#!/bin/bash
#
# record_and_transcribe.sh
# Core logic entry point for whisper-ptt
#
# This is a cross-platform entry point that detects the OS/desktop environment
# and delegates to the appropriate platform-specific implementation.
#
# Currently supported:
# - Linux with i3 window manager
# - Linux with GNOME desktop environment (X11 session)
#
# Future expansions:
# - macOS
# - Windows (WSL)
# - Other Linux desktop environments (KDE, etc.)
# - GNOME Wayland session support
#

# Detect OS and desktop environment
detect_platform() {
    if [ "$(uname)" = "Linux" ]; then
        # Check for i3 window manager (priority over GNOME)
        if pgrep -x i3 >/dev/null; then
            echo "linux-i3"
            return 0
        fi

        # Check for GNOME desktop environment
        if [ "$XDG_CURRENT_DESKTOP" = "GNOME" ] || [ "$XDG_CURRENT_DESKTOP" = "ubuntu:GNOME" ]; then
            echo "linux-gnome"
            return 0
        fi

        echo "linux-unknown"
        return 1
    elif [ "$(uname)" = "Darwin" ]; then
        echo "macos"
        return 1  # Not yet implemented
    else
        echo "unknown"
        return 1
    fi
}

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Detect platform
PLATFORM=$(detect_platform)
PLATFORM_STATUS=$?

if [ $PLATFORM_STATUS -ne 0 ]; then
    echo "Error: Platform '$PLATFORM' is not yet supported" >&2
    echo "Currently supported: Linux + i3, Linux + GNOME (X11 session)" >&2
    exit 1
fi

# Delegate to platform-specific implementation
PLATFORM_DIR="$PROJECT_ROOT/$PLATFORM"

if [ ! -d "$PLATFORM_DIR" ]; then
    echo "Error: Platform directory not found: $PLATFORM_DIR" >&2
    exit 1
fi

# Execute platform-specific start or stop script based on argument
case "${1:-start}" in
    start)
        exec "$PLATFORM_DIR/whisper-ptt-start.sh"
        ;;
    stop)
        exec "$PLATFORM_DIR/whisper-ptt-stop.sh"
        ;;
    *)
        echo "Usage: $0 {start|stop}" >&2
        exit 1
        ;;
esac
