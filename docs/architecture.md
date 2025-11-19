# whisper-ptt Architecture

## Overview

whisper-ptt is a Push-to-Talk (PTT) voice input system that uses whisper.cpp for speech recognition. It provides real-time visual feedback through i3blocks and automatically types recognized text into the active window.

## System Components

### 1. Core Components

- **whisper.cpp** - OpenAI's Whisper model compiled with CUDA support for fast GPU-accelerated speech recognition
- **ffmpeg** - Audio format conversion (raw PCM → WAV)
- **arecord** (ALSA) - Audio recording from microphone
- **xdotool** - X11 automation for typing text into active window

### 2. whisper-ptt Scripts

```
core/
  └── record_and_transcribe.sh    # Cross-platform entry point (future)

linux-i3/
  ├── whisper-ptt-start.sh        # Start recording on PTT press
  ├── whisper-ptt-stop.sh         # Stop recording, transcribe, and type
  └── voice_status_block.sh       # i3blocks status display

config/
  └── whisper-ptt.conf.example    # User configuration template
```

## Process Flow

### PTT Key Press Flow

```
┌─────────────────────────────────────────────────────────────┐
│                     USER INTERACTION                        │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
                     ┌────────────────┐
                     │  Press Mod+S   │
                     └────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │  i3: Execute whisper-ptt-start.sh       │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │  1. Check if already recording (PID)    │
        │  2. Update status: "🎤 Recording..."    │
        │  3. Remove old raw file                 │
        │  4. Start arecord (raw PCM)             │
        │  5. Save process PID                    │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │  Audio recording in progress...         │
        │  (Background process continues)         │
        └─────────────────────────────────────────┘
```

### PTT Key Release Flow

```
                     ┌────────────────┐
                     │  Release Mod+S │
                     └────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │  i3: Execute whisper-ptt-stop.sh        │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │  1. Kill recording process (via PID)    │
        │  2. Update status: "🧠 Converting..."   │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │  ffmpeg: Convert RAW → WAV              │
        │  (s16le, 16kHz, mono)                   │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │  Update status: "🧠 Processing..."      │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │  whisper.cpp: Transcribe audio          │
        │  - Model: ggml-medium.bin               │
        │  - Language: Japanese                   │
        │  - Threads: 12 (configurable)           │
        │  - Output: text file                    │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │  Restore focus to original window       │
        │  (using saved window ID)                │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │  Update status: "✏️ Typing..."          │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │  xdotool: Type text into active window  │
        │  - Clear modifier keys (Mod+S)          │
        │  - Configurable typing delay            │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │  Update status: "✔️ Done" → "Idle"      │
        └─────────────────────────────────────────┘
```

## Status Display (i3blocks)

The status is displayed in i3blocks with color-coded states:

```
┌─────────────────────────────────────────────────────────────┐
│                     STATUS FILE FORMAT                      │
│                   (~/.config/i3blocks/voice_status)         │
└─────────────────────────────────────────────────────────────┘

Format: "Text|Color"

States:
  🎤 Recording...  |#ff4444  (Red)
  🧠 Converting... |#ffaa00  (Orange)
  🧠 Processing... |#ffaa00  (Orange)
  ✏️ Typing...     |#33aaff  (Blue)
  ✔️ Done         |#44dd44  (Green)
  Idle            |#ffffff  (White)
```

The `voice_status_block.sh` script:
1. Reads the status file
2. Parses text and color (separated by `|`)
3. Outputs in i3blocks format (full_text, short_text, color)
4. Updates every 1 second (configurable)

## Audio Format

whisper.cpp requires specific audio format:

- **Format**: S16_LE (Signed 16-bit Little Endian)
- **Sample Rate**: 16000 Hz (16 kHz)
- **Channels**: 1 (Mono)
- **Container**: WAV (converted from raw PCM)

Recording flow:
```
Microphone → arecord (RAW PCM) → ffmpeg → WAV → whisper.cpp
```

## Configuration System

Configuration is loaded in this order:

1. **~/.config/whisper-ptt/whisper-ptt.conf** (user config)
2. **Built-in defaults** (if config not found)

Key configuration parameters:
- Whisper model path and settings (model, language, threads)
- Audio device and format
- File paths (temp files, status file, active window file)
- xdotool typing delay
- Status messages and colors

## File Management

Temporary files used during operation:

- `/tmp/voice_input.raw` - Raw PCM audio from arecord
- `/tmp/voice_input.wav` - Converted WAV file
- `/tmp/voice_input.wav.txt` - Transcribed text from whisper.cpp
- `/tmp/voice_record_pid` - PID of recording process
- `/tmp/voice_active_window` - Window ID to restore focus after transcription
- `~/.config/i3blocks/voice_status` - Current status for i3blocks

## Platform Abstraction

The project is designed for future cross-platform support:

```
core/record_and_transcribe.sh
    │
    ├── Detects OS and desktop environment
    │
    ├── linux-i3/ (implemented)
    │   ├── whisper-ptt-start.sh
    │   └── whisper-ptt-stop.sh
    │
    ├── macos/ (future)
    │   └── ...
    │
    └── windows/ (future)
        └── ...
```

Currently, only Linux + i3 is implemented. The core script provides hooks for adding other platforms.

## Security Considerations

- Temporary files are stored in `/tmp` and overwritten on each use
- No persistent audio storage (unless whisper.cpp fails)
- PID file prevents duplicate recording processes
- File permissions should be set appropriately for user-only access

## Performance Notes

- **CUDA acceleration** is critical for real-time performance
- **Medium model** provides good balance of speed and accuracy
- **Thread count** should match CPU cores (default: 12)
- **Recording format** (raw PCM) minimizes overhead during recording
- **Conversion** happens after recording, not during

## Dependencies Summary

Required packages:
```bash
# Audio
alsa-utils      # arecord
ffmpeg          # audio conversion

# X11 automation
xdotool         # typing automation

# Speech recognition
whisper.cpp     # with CUDA support
```

Optional:
```bash
# GPU acceleration
nvidia-cuda-toolkit  # for CUDA support in whisper.cpp
```
