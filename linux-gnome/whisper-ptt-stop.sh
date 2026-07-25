#!/bin/bash
#
# whisper-ptt-stop.sh
# Push-to-Talk voice recording stop and transcription script for Linux + GNOME
#
# This script:
# 1. Stops the audio recording process
# 2. Converts raw PCM to WAV format using ffmpeg
# 3. Transcribes the audio using whisper.cpp
# 4. Types the transcribed text into the active window using xdotool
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
# shellcheck source=../common/transcribe.sh
. "$PROJECT_ROOT/common/transcribe.sh"
# shellcheck source=../common/platform.sh
. "$PROJECT_ROOT/common/platform.sh"
# shellcheck source=./platform_impl.sh
. "$SCRIPT_DIR/platform_impl.sh"

# Load configuration
load_whisper_config

# Take the stop lock. The VAD watcher and a manual toggle can fire at almost
# the same moment; mkdir is atomic, so only the first one proceeds and the
# text is never transcribed and typed twice.
STOP_LOCK="${STOP_LOCK:-/tmp/voice_stop_lock}"
mkdir "$STOP_LOCK" 2>/dev/null || exit 0
trap 'rmdir "$STOP_LOCK" 2>/dev/null' EXIT

# Stop the VAD watcher if it is still running (manual toggle case)
VAD_PIDFILE="${VAD_PIDFILE:-/tmp/voice_vad_pid}"
if [ -f "$VAD_PIDFILE" ]; then
    VAD_PID=$(cat "$VAD_PIDFILE" 2>/dev/null)
    [ -n "$VAD_PID" ] && [ "$VAD_PID" != "$$" ] && kill "$VAD_PID" 2>/dev/null
    rm -f "$VAD_PIDFILE"
fi

# Stop recording process
stop_recording

# Exit if no recording was made
convert_to_wav || exit 0

# Update status: Converting
platform_update_status "$STATUS_CONVERTING"

# Update status: Processing
platform_update_status "$STATUS_PROCESSING"

# Run transcription
run_transcription

# Get transcribed text
TEXT=$(get_transcribed_text)

# Restore focus to the original window
platform_restore_window_focus

# Update status: Typing
platform_update_status "$STATUS_TYPING"

# Type the transcribed text
platform_type_text "$TEXT"

# Update status: Done
platform_update_status "$STATUS_DONE"
sleep 1

# Reset to idle status
platform_update_status "$STATUS_IDLE"
