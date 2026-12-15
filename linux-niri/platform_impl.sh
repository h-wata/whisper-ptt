#!/bin/bash
#
# platform_impl.sh
# niri (Wayland) specific implementation
#
# Uses `niri msg` for window focus and wtype for typing.
#

# Save the focused window ID
platform_get_active_window() {
    niri msg --json focused-window 2>/dev/null \
        | sed -n 's/^{"id":\([0-9]*\).*/\1/p' > "$ACTIVE_WIN_FILE"
    [ -s "$ACTIVE_WIN_FILE" ]
}

# Restore focus to the saved window
platform_restore_window_focus() {
    [ -s "$ACTIVE_WIN_FILE" ] || return 1
    niri msg action focus-window --id "$(cat "$ACTIVE_WIN_FILE")" 2>/dev/null
}

# Type text into the focused window
# Args: $1 = text to type
platform_type_text() {
    [ -n "$1" ] || return 0
    wtype -d "${XDOTOOL_DELAY:-0}" -- "$1"
}

# Write status (no bar integration on niri yet)
# Args: $1 = status message (format: "text|color")
platform_update_status() {
    echo "$1" > "$STATUS_FILE"
}
