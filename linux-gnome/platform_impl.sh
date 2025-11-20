#!/bin/bash
#
# platform_impl.sh
# GNOME desktop environment specific implementation
#
# This script implements the platform abstraction interface for GNOME.
# It uses xdotool for window management (X11 session only) and notify-send for notifications.
#
# NOTE: This implementation currently supports X11 sessions only.
# For Wayland support, see future enhancements.
#

# Get the currently active window ID
platform_get_active_window() {
    # Using xdotool (works in X11 session)
    xdotool getactivewindow > "$ACTIVE_WIN_FILE" 2>/dev/null
    return $?
}

# Restore focus to the saved window
platform_restore_window_focus() {
    if [ -f "$ACTIVE_WIN_FILE" ]; then
        WIN_ID=$(cat "$ACTIVE_WIN_FILE")
        if [ -n "$WIN_ID" ]; then
            # Using xdotool (works in X11 session)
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
    # Using xdotool (works in X11 session)
    # --delay: milliseconds between keystrokes
    # --clearmodifiers: release any held modifier keys before typing
    xdotool type --delay "$XDOTOOL_DELAY" --clearmodifiers "$text"
    return $?
}

# Update status display using notify-send
# Args: $1 = status message (format: "text|color")
platform_update_status() {
    local status="$1"
    local status_text="${status%%|*}"

    # Send desktop notification
    # -u low: low urgency (non-intrusive)
    # -t 2000: display for 2 seconds
    notify-send -u low -t 2000 "Voice PTT" "$status_text" 2>/dev/null

    return $?
}
