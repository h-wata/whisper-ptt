#!/bin/bash
#
# whisper-ptt-toggle.sh
# Push-to-Talk voice recording toggle script for Linux + GNOME
#
# This script toggles between recording and transcribing:
# - If not recording: starts recording
# - If recording: stops recording and transcribes
#
# NOTE: Requires X11 session (Wayland support coming in future version)
#

# Get script directory (resolve symlinks)
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Load common modules
# shellcheck source=../common/load_config.sh
. "$PROJECT_ROOT/common/load_config.sh"

# Load configuration
load_whisper_config

# Check if currently recording
if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
    # Currently recording - stop and transcribe
    exec "$SCRIPT_DIR/whisper-ptt-stop.sh"
else
    # Not recording - start recording
    exec "$SCRIPT_DIR/whisper-ptt-start.sh"
fi
