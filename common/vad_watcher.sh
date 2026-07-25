#!/bin/bash
#
# vad_watcher.sh
# Voice Activity Detection watcher for whisper-ptt (toggle mode)
#
# Runs in the background while recording is in progress. It periodically
# measures the audio level of the most recent slice of the RAW file and
# triggers the stop script once the user has stopped speaking.
#
# Usage: vad_watcher.sh <path-to-stop-script>
#
# The watcher exits on its own when recording ends by any other means
# (manual toggle, arecord crash), so it never outlives a recording.
#

STOP_SCRIPT="$1"
[ -n "$STOP_SCRIPT" ] || exit 1

# Get script directory (resolve symlinks)
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# The stop script lives in the platform directory, so the platform
# implementation can be loaded from next to it
PLATFORM_DIR="$(dirname "$(readlink -f "$STOP_SCRIPT")")"

# shellcheck source=./load_config.sh
. "$PROJECT_ROOT/common/load_config.sh"
# shellcheck source=./audio.sh
. "$PROJECT_ROOT/common/audio.sh"
# shellcheck source=./platform.sh
. "$PROJECT_ROOT/common/platform.sh"
# shellcheck source=/dev/null
. "$PLATFORM_DIR/platform_impl.sh"

load_whisper_config

# Apply defaults here as well, so an existing config file without VAD_*
# entries still gets sensible behavior
VAD_ENABLED="${VAD_ENABLED:-1}"
VAD_SILENCE_DURATION="${VAD_SILENCE_DURATION:-2.0}"
VAD_THRESHOLD_DB="${VAD_THRESHOLD_DB:--40}"
VAD_CHECK_INTERVAL="${VAD_CHECK_INTERVAL:-0.3}"
VAD_WINDOW_MS="${VAD_WINDOW_MS:-300}"
VAD_NO_SPEECH_TIMEOUT="${VAD_NO_SPEECH_TIMEOUT:-10}"
VAD_MAX_DURATION="${VAD_MAX_DURATION:-300}"
VAD_PIDFILE="${VAD_PIDFILE:-/tmp/voice_vad_pid}"

[ "$VAD_ENABLED" = "1" ] || exit 0

# Record our own PID so the next recording can clean up a stale watcher
echo $$ > "$VAD_PIDFILE"
trap 'rm -f "$VAD_PIDFILE"' EXIT

# Durations are tracked in integer milliseconds against the wall clock.
# Measuring each tick (rather than assuming it took exactly the configured
# interval) keeps the silence duration accurate, since spawning ffmpeg adds
# a noticeable amount of time on top of the sleep.
to_ms() {
    awk -v v="$1" 'BEGIN { printf "%d", v * 1000 }'
}

now_ms() {
    date +%s%3N
}

SILENCE_LIMIT_MS=$(to_ms "$VAD_SILENCE_DURATION")
NO_SPEECH_LIMIT_MS=$(to_ms "$VAD_NO_SPEECH_TIMEOUT")
MAX_DURATION_MS=$(to_ms "$VAD_MAX_DURATION")

# Bytes covering the measurement window: rate * bytes_per_sample * channels
WINDOW_BYTES=$(awk -v r="$AUDIO_RATE" -v c="$AUDIO_CHANNELS" -v ms="$VAD_WINDOW_MS" \
                   'BEGIN { printf "%d", r * 2 * c * ms / 1000 }')

# Measure the mean volume (dBFS) of the tail of the RAW file
# Outputs: mean volume in dB, or nothing if it cannot be measured
measure_tail_dbfs() {
    [ -f "$RAW_FILE" ] || return 1

    tail -c "$WINDOW_BYTES" "$RAW_FILE" 2>/dev/null \
        | ffmpeg -hide_banner -nostdin \
                 -f s16le -ar "$AUDIO_RATE" -ac "$AUDIO_CHANNELS" \
                 -i pipe:0 -af volumedetect -f null - 2>&1 \
        | awk '/mean_volume:/ { print $(NF-1); exit }'
}

# Check whether recording is still in progress
recording_active() {
    [ -f "$PIDFILE" ] || return 1
    REC_PID=$(cat "$PIDFILE" 2>/dev/null)
    [ -n "$REC_PID" ] && kill -0 "$REC_PID" 2>/dev/null
}

SPEECH_DETECTED=0
SILENCE_MS=0
ELAPSED_MS=0
LAST_MS=$(now_ms)

while true; do
    sleep "$VAD_CHECK_INTERVAL"

    NOW=$(now_ms)
    DELTA_MS=$((NOW - LAST_MS))
    LAST_MS=$NOW
    ELAPSED_MS=$((ELAPSED_MS + DELTA_MS))

    # Recording ended by other means (manual toggle, arecord died)
    recording_active || exit 0

    # Hard cap so a forgotten recording cannot run forever
    if [ "$MAX_DURATION_MS" -gt 0 ] && [ "$ELAPSED_MS" -ge "$MAX_DURATION_MS" ]; then
        break
    fi

    DBFS=$(measure_tail_dbfs)

    if [ -n "$DBFS" ] && awk -v d="$DBFS" -v t="$VAD_THRESHOLD_DB" 'BEGIN { exit !(d > t) }'; then
        # Speech
        SPEECH_DETECTED=1
        SILENCE_MS=0
    else
        # Silence (or nothing measurable yet)
        SILENCE_MS=$((SILENCE_MS + DELTA_MS))

        if [ "$SPEECH_DETECTED" = "1" ]; then
            # Stop once the user has been quiet long enough after speaking
            [ "$SILENCE_MS" -ge "$SILENCE_LIMIT_MS" ] && break
        elif [ "$NO_SPEECH_LIMIT_MS" -gt 0 ] && [ "$ELAPSED_MS" -ge "$NO_SPEECH_LIMIT_MS" ]; then
            # Nothing was ever said: abort without transcribing, so whisper
            # is never fed pure silence (which makes it hallucinate text)
            stop_recording
            rm -f "$RAW_FILE"
            platform_update_status "$STATUS_IDLE"
            exit 0
        fi
    fi
done

# Hand over to the stop script, which stops recording and transcribes.
# It takes the stop lock, so a manual toggle racing with us runs only once.
rm -f "$VAD_PIDFILE"
trap - EXIT
exec "$STOP_SCRIPT"
