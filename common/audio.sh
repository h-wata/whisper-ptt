#!/bin/bash
#
# audio.sh
# Common audio recording and conversion functions for whisper-ptt
#
# This script provides platform-independent audio operations.
#

# Start audio recording
# Returns: 0 on success, 1 if already recording
start_recording() {
    # Check if already recording (prevent duplicate processes)
    if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
        return 1
    fi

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
    return 0
}

# Stop audio recording
# Returns: 0 on success
stop_recording() {
    if [ -f "$PIDFILE" ]; then
        REC_PID=$(cat "$PIDFILE" 2>/dev/null)
        if [ -n "$REC_PID" ] && kill -0 "$REC_PID" 2>/dev/null; then
            kill "$REC_PID" 2>/dev/null
            wait "$REC_PID" 2>/dev/null
        fi
        rm -f "$PIDFILE"
    fi
    return 0
}

# Convert raw PCM to WAV format
# Returns: 0 on success, 1 if raw file doesn't exist
convert_to_wav() {
    # Check if raw file exists
    [ -f "$RAW_FILE" ] || return 1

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

    return $?
}
