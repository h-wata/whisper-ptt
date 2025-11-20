#!/bin/bash
#
# platform.sh
# Platform abstraction interface for whisper-ptt
#
# This script defines the interface that platform-specific implementations
# must provide. Each platform should source this file and implement these functions.
#

# Platform-specific functions that must be implemented:
#
# platform_get_active_window()
#   Save the currently active window ID/info to restore focus later.
#   This ensures typed text goes to the window that was active when PTT was pressed.
#   Returns: 0 on success
#
# platform_restore_window_focus()
#   Restore focus to the window that was active when PTT was pressed.
#   Returns: 0 on success
#
# platform_type_text(text)
#   Type the given text into the currently active window.
#   Args:
#     $1: text to type
#   Returns: 0 on success
#
# platform_update_status(status_message)
#   Update the platform-specific status display.
#   Args:
#     $1: status message (format: "text|color")
#   Returns: 0 on success

# Default no-op implementations (to be overridden by platform_impl.sh)
platform_get_active_window() {
    echo "Warning: platform_get_active_window not implemented" >&2
    return 1
}

platform_restore_window_focus() {
    echo "Warning: platform_restore_window_focus not implemented" >&2
    return 1
}

platform_type_text() {
    echo "Warning: platform_type_text not implemented" >&2
    return 1
}

platform_update_status() {
    echo "Warning: platform_update_status not implemented" >&2
    return 1
}
