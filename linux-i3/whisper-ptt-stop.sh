#!/bin/bash
#
# whisper-ptt-stop.sh
# Push-to-Talk voice recording stop and transcription script for Linux + i3
#
# This script:
# 1. Stops the audio recording process
# 2. Converts raw PCM to WAV format using ffmpeg
# 3. Transcribes the audio using whisper.cpp
# 4. Types the transcribed text into the active window using xdotool
#

# Load configuration
CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/whisper-ptt/whisper-ptt.conf"
if [ -f "$CONFIG_FILE" ]; then
    # shellcheck source=/dev/null
    . "$CONFIG_FILE"
else
    # Fallback to default values if config not found
    RAW_FILE="${RAW_FILE:-/tmp/voice_input.raw}"
    WAV_FILE="${WAV_FILE:-/tmp/voice_input.wav}"
    PIDFILE="${PIDFILE:-/tmp/voice_record_pid}"
    ACTIVE_WIN_FILE="${ACTIVE_WIN_FILE:-/tmp/voice_active_window}"
    STATUS_FILE="${STATUS_FILE:-$HOME/.config/i3blocks/voice_status}"
    WHISPER_DIR="${WHISPER_DIR:-$HOME/work/whisper.cpp}"
    WHISPER_MODEL="${WHISPER_MODEL:-$WHISPER_DIR/models/ggml-medium.bin}"
    WHISPER_LANGUAGE="${WHISPER_LANGUAGE:-ja}"
    WHISPER_THREADS="${WHISPER_THREADS:-4}"
    XDOTOOL_DELAY="${XDOTOOL_DELAY:-40}"
    AUDIO_RATE="${AUDIO_RATE:-16000}"
    AUDIO_CHANNELS="${AUDIO_CHANNELS:-1}"
    STATUS_CONVERTING="${STATUS_CONVERTING:-🧠 Converting...|#ffaa00}"
    STATUS_PROCESSING="${STATUS_PROCESSING:-🧠 Processing...|#ffaa00}"
    STATUS_TYPING="${STATUS_TYPING:-✏️ Typing...|#33aaff}"
    STATUS_DONE="${STATUS_DONE:-✔️ Done|#44dd44}"
    STATUS_IDLE="${STATUS_IDLE:-Idle|#ffffff}"
fi

# Stop recording process
if [ -f "$PIDFILE" ]; then
    REC_PID=$(cat "$PIDFILE" 2>/dev/null)
    if [ -n "$REC_PID" ] && kill -0 "$REC_PID" 2>/dev/null; then
        kill "$REC_PID" 2>/dev/null
        wait "$REC_PID" 2>/dev/null
    fi
    rm -f "$PIDFILE"
fi

# Exit if no recording was made (raw file doesn't exist)
[ -f "$RAW_FILE" ] || exit 0

# Update status: Converting
echo "$STATUS_CONVERTING" > "$STATUS_FILE"

# Convert raw PCM to WAV format using ffmpeg
# -y: overwrite output file without asking
# -f s16le: input format is signed 16-bit little endian PCM
# -ar: audio sample rate
# -ac: audio channels
ffmpeg -y \
       -f s16le \
       -ar "$AUDIO_RATE" \
       -ac "$AUDIO_CHANNELS" \
       -i "$RAW_FILE" \
       "$WAV_FILE" >/dev/null 2>&1

# Update status: Processing
echo "$STATUS_PROCESSING" > "$STATUS_FILE"

# Run whisper.cpp for speech recognition
# -m: model file path
# -f: input audio file
# -l: language
# -t: number of threads
# -otxt: output as text file (creates ${WAV_FILE}.txt)
"$WHISPER_DIR/build/bin/whisper-cli" \
    -m "$WHISPER_MODEL" \
    -f "$WAV_FILE" \
    -l "$WHISPER_LANGUAGE" \
    -t "$WHISPER_THREADS" \
    -otxt >/dev/null 2>&1

# Read transcribed text and trim whitespace
TEXT_FILE="${WAV_FILE}.txt"
TEXT=""
if [ -f "$TEXT_FILE" ]; then
    TEXT=$(cat "$TEXT_FILE" | xargs)
fi

# Restore focus to the original window (the one active when PTT was pressed)
# This ensures the transcribed text is typed into the correct window
if [ -f "$ACTIVE_WIN_FILE" ]; then
    WIN_ID=$(cat "$ACTIVE_WIN_FILE")
    if [ -n "$WIN_ID" ]; then
        xdotool windowactivate --sync "$WIN_ID" 2>/dev/null
    fi
fi

# Update status: Typing
echo "$STATUS_TYPING" > "$STATUS_FILE"

# Type the transcribed text into active window
# --delay: milliseconds between keystrokes
# --clearmodifiers: release any held modifier keys (like Mod) before typing
xdotool type --delay "$XDOTOOL_DELAY" --clearmodifiers "$TEXT"

# Update status: Done
echo "$STATUS_DONE" > "$STATUS_FILE"
sleep 1

# Reset to idle status
echo "$STATUS_IDLE" > "$STATUS_FILE"
