#!/bin/bash
#
# load_config.sh
# Common configuration loader for whisper-ptt
#
# This script provides a centralized configuration loading mechanism
# used by all platform-specific implementations.
#

load_whisper_config() {
    CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/whisper-ptt/whisper-ptt.conf"

    if [ -f "$CONFIG_FILE" ]; then
        # shellcheck source=/dev/null
        . "$CONFIG_FILE"
    else
        # Set default values if config not found
        RAW_FILE="${RAW_FILE:-/tmp/voice_input.raw}"
        WAV_FILE="${WAV_FILE:-/tmp/voice_input.wav}"
        PIDFILE="${PIDFILE:-/tmp/voice_record_pid}"
        ACTIVE_WIN_FILE="${ACTIVE_WIN_FILE:-/tmp/voice_active_window}"
        STATUS_FILE="${STATUS_FILE:-${XDG_CONFIG_HOME:-$HOME/.config}/i3blocks/voice_status}"

        # Audio settings
        AUDIO_DEVICE="${AUDIO_DEVICE:-pulse}"
        AUDIO_FORMAT="${AUDIO_FORMAT:-S16_LE}"
        AUDIO_RATE="${AUDIO_RATE:-16000}"
        AUDIO_CHANNELS="${AUDIO_CHANNELS:-1}"

        # Noise reduction settings
        NOISE_REDUCTION="${NOISE_REDUCTION:-1}"
        NR_HIGHPASS="${NR_HIGHPASS:-80}"
        NR_LOWPASS="${NR_LOWPASS:-7000}"
        NR_DENOISE="${NR_DENOISE:-1}"
        NR_DENOISE_AMOUNT="${NR_DENOISE_AMOUNT:-12}"
        NR_NOISE_FLOOR="${NR_NOISE_FLOOR:--25}"
        NR_NORMALIZE="${NR_NORMALIZE:-1}"

        # VAD (auto-stop) settings - GNOME toggle mode only
        VAD_ENABLED="${VAD_ENABLED:-1}"
        VAD_SILENCE_DURATION="${VAD_SILENCE_DURATION:-2.0}"
        VAD_THRESHOLD_DB="${VAD_THRESHOLD_DB:--40}"
        VAD_CHECK_INTERVAL="${VAD_CHECK_INTERVAL:-0.3}"
        VAD_WINDOW_MS="${VAD_WINDOW_MS:-300}"
        VAD_NO_SPEECH_TIMEOUT="${VAD_NO_SPEECH_TIMEOUT:-10}"
        VAD_MAX_DURATION="${VAD_MAX_DURATION:-300}"
        VAD_PIDFILE="${VAD_PIDFILE:-/tmp/voice_vad_pid}"
        STOP_LOCK="${STOP_LOCK:-/tmp/voice_stop_lock}"

        # Whisper settings
        WHISPER_DIR="${WHISPER_DIR:-$HOME/work/whisper.cpp}"
        WHISPER_MODEL="${WHISPER_MODEL:-$WHISPER_DIR/models/ggml-medium.bin}"
        WHISPER_LANGUAGE="${WHISPER_LANGUAGE:-ja}"
        WHISPER_THREADS="${WHISPER_THREADS:-4}"

        # Typing settings
        XDOTOOL_DELAY="${XDOTOOL_DELAY:-40}"

        # Status messages (format: "text|color")
        STATUS_RECORDING="${STATUS_RECORDING:-🎤 Recording...|#ff4444}"
        STATUS_CONVERTING="${STATUS_CONVERTING:-🧠 Converting...|#ffaa00}"
        STATUS_PROCESSING="${STATUS_PROCESSING:-🧠 Processing...|#ffaa00}"
        STATUS_TYPING="${STATUS_TYPING:-✏️ Typing...|#33aaff}"
        STATUS_DONE="${STATUS_DONE:-✔️ Done|#44dd44}"
        STATUS_IDLE="${STATUS_IDLE:-Idle|#ffffff}"
    fi
}
