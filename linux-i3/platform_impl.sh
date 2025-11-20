#!/bin/bash
#
# platform_impl.sh
# i3 window manager specific implementation
#
# This script implements the platform abstraction interface for i3.
# It uses xdotool for window management and i3blocks for status display.
#

# Get the currently active window ID
platform_get_active_window() {
    xdotool getactivewindow > "$ACTIVE_WIN_FILE" 2>/dev/null
    return $?
}

# Restore focus to the saved window
platform_restore_window_focus() {
    if [ -f "$ACTIVE_WIN_FILE" ]; then
        WIN_ID=$(cat "$ACTIVE_WIN_FILE")
        if [ -n "$WIN_ID" ]; then
            xdotool windowactivate --sync "$WIN_ID" 2>/dev/null
            return $?
        fi
    fi
    return 1
}

# Type text into the active window
# Args: $1 = text to type
platform_type_text() {
    local text="$1"
    # --delay: milliseconds between keystrokes
    # --clearmodifiers: release any held modifier keys (like Mod) before typing
    xdotool type --delay "$XDOTOOL_DELAY" --clearmodifiers "$text"
    return $?
}

# Update i3blocks status
# Args: $1 = status message (format: "text|color")
platform_update_status() {
    local status="$1"
    echo "$status" > "$STATUS_FILE"
    return $?
}
