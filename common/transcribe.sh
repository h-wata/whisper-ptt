#!/bin/bash
#
# transcribe.sh
# Common speech recognition functions for whisper-ptt
#
# This script provides platform-independent whisper.cpp operations.
#

# Run whisper.cpp for speech recognition
# Returns: 0 on success, 1 on failure
run_transcription() {
    # Check if WAV file exists
    [ -f "$WAV_FILE" ] || return 1

    # Remove the previous result so a failed run never re-types stale text
    rm -f "${WAV_FILE}.txt"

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
        -otxt >/dev/null 2>&1 || { rm -f "${WAV_FILE}.txt"; return 1; }
}

# Read transcribed text from output file
# Returns: transcribed text (trimmed)
get_transcribed_text() {
    TEXT_FILE="${WAV_FILE}.txt"
    TEXT=""

    if [ -f "$TEXT_FILE" ]; then
        TEXT=$(cat "$TEXT_FILE" | xargs)
    fi

    echo "$TEXT"
}
