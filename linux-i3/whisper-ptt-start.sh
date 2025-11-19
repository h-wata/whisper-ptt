#!/bin/bash
#
# whisper-ptt-start.sh
# Push-to-Talk voice recording start script for Linux + i3
#
# This script starts audio recording when PTT key is pressed.
# It records raw PCM audio using arecord until the PTT key is released.
#

# Load configuration
CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/whisper-ptt/whisper-ptt.conf"
if [ -f "$CONFIG_FILE" ]; then
    # shellcheck source=/dev/null
    . "$CONFIG_FILE"
else
    # Fallback to default values if config not found
    RAW_FILE="${RAW_FILE:-/tmp/voice_input.raw}"
    PIDFILE="${PIDFILE:-/tmp/voice_record_pid}"
    ACTIVE_WIN_FILE="${ACTIVE_WIN_FILE:-/tmp/voice_active_window}"
    STATUS_FILE="${STATUS_FILE:-$HOME/.config/i3blocks/voice_status}"
    AUDIO_DEVICE="${AUDIO_DEVICE:-pulse}"
    AUDIO_FORMAT="${AUDIO_FORMAT:-S16_LE}"
    AUDIO_RATE="${AUDIO_RATE:-16000}"
    AUDIO_CHANNELS="${AUDIO_CHANNELS:-1}"
    STATUS_RECORDING="${STATUS_RECORDING:-🎤 Recording...|#ff4444}"
fi

# Check if already recording (prevent duplicate processes)
if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
    exit 0
fi

# Save the currently active window ID to restore focus later
# This ensures typed text goes to the window that was active when PTT was pressed
xdotool getactivewindow > "$ACTIVE_WIN_FILE" 2>/dev/null

# Update status for i3blocks
echo "$STATUS_RECORDING" > "$STATUS_FILE"

# Remove old raw file if exists
rm -f "$RAW_FILE"

# Start recording raw PCM audio
# -D: device name
# -f: audio format (S16_LE = Signed 16-bit Little Endian)
# -r: sample rate (16000 Hz required by whisper.cpp)
# -c: channels (1 = mono)
# -t: file type (raw = headerless PCM)
arecord -D "$AUDIO_DEVICE" \
        -f "$AUDIO_FORMAT" \
        -r "$AUDIO_RATE" \
        -c "$AUDIO_CHANNELS" \
        -t raw "$RAW_FILE" &

# Save PID for later termination
echo $! > "$PIDFILE"
