#!/bin/bash
#
# whisper-ptt-start.sh
# Push-to-Talk voice recording start script for Linux + GNOME
#
# This script starts audio recording when PTT key is pressed.
# It records raw PCM audio using arecord until the PTT key is released.
#
# NOTE: Requires X11 session (Wayland support coming in future version)
#

# Get script directory (resolve symlinks)
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Load common modules
# shellcheck source=../common/load_config.sh
. "$PROJECT_ROOT/common/load_config.sh"
# shellcheck source=../common/audio.sh
. "$PROJECT_ROOT/common/audio.sh"
# shellcheck source=../common/platform.sh
. "$PROJECT_ROOT/common/platform.sh"
# shellcheck source=./platform_impl.sh
. "$SCRIPT_DIR/platform_impl.sh"

# Load configuration
load_whisper_config

# Start recording (exits silently if already recording)
start_recording || exit 0

# Save the currently active window ID
platform_get_active_window

# Update status
platform_update_status "$STATUS_RECORDING"
