# whisper-ptt

Push-to-Talk voice input system using Whisper.cpp for Linux desktop environments.

## Features

- **Push-to-Talk (PTT)** - Press a key to record, release to transcribe
- **GPU-accelerated** - Uses whisper.cpp with CUDA for fast transcription
- **Real-time status** - Visual feedback via status bar (i3blocks) or notifications (GNOME)
- **Auto-typing** - Recognized text is automatically typed into the active window
- **Smart focus** - Remembers and restores the window active when PTT was pressed
- **Modifier key handling** - Automatically clears modifier keys before typing
- **Multi-platform** - Supports i3 window manager and GNOME desktop environment
- **Configurable** - Easy customization via config file
- **Multilingual** - Supports all languages supported by OpenAI Whisper

## Demo

Press and hold your PTT key (e.g., `Super+S`) → Speak → Release → Text appears automatically

**i3**: Status bar shows: 🎤 Recording... → 🧠 Processing... → ✏️ Typing... → ✔️ Done

**GNOME**: Desktop notifications show progress

## Requirements

### System Requirements

- Linux with one of the following desktop environments:
  - **i3 window manager** (fully supported)
  - **GNOME** (X11 session only, Wayland support planned)
- NVIDIA GPU (for CUDA acceleration, optional but recommended)
- Microphone

### Dependencies

```bash
# Audio tools
sudo apt install alsa-utils ffmpeg

# X11 automation
sudo apt install xdotool

# GNOME notifications (for GNOME users)
sudo apt install libnotify-bin

# Optional: CUDA support for GPU acceleration
sudo apt install nvidia-cuda-toolkit
```

### whisper.cpp Installation

You need to build whisper.cpp with CUDA support:

```bash
cd ~/work  # or your preferred directory
git clone https://github.com/ggml-org/whisper.cpp.git
cd whisper.cpp

# Build with CUDA support (recommended)
cmake -B build -DGGML_CUDA=1
cmake --build build -j --config Release

# Or build CPU-only version
# cmake -B build
# cmake --build build -j --config Release

# Download a model (medium recommended for Japanese)
bash models/download-ggml-model.sh medium

# Test the installation
./build/bin/whisper-cli -m models/ggml-medium.bin -f samples/jfk.wav
```

For detailed whisper.cpp installation instructions, see: https://github.com/ggml-org/whisper.cpp

## Installation

### 1. Clone this repository

```bash
git clone https://github.com/h-wata/whisper-ptt.git
cd whisper-ptt
```

### 2. Install scripts

Create symbolic links for scripts in your PATH (e.g., `~/.local/bin/`):

```bash
# Create bin directory if it doesn't exist
mkdir -p ~/.local/bin

# For i3 Window Manager
ln -sf $(pwd)/linux-i3/whisper-ptt-start.sh ~/.local/bin/
ln -sf $(pwd)/linux-i3/whisper-ptt-stop.sh ~/.local/bin/

# For GNOME Desktop
ln -sf $(pwd)/linux-gnome/whisper-ptt-toggle.sh ~/.local/bin/
# (Optional: also create start/stop scripts if you prefer separate keys)
ln -sf $(pwd)/linux-gnome/whisper-ptt-start.sh ~/.local/bin/
ln -sf $(pwd)/linux-gnome/whisper-ptt-stop.sh ~/.local/bin/

# Create symbolic link for i3blocks script (i3 only)
mkdir -p ~/.config/i3blocks
ln -sf $(pwd)/linux-i3/voice_status_block.sh ~/.config/i3blocks/
```

### 3. Configure whisper-ptt

```bash
# Create config directory
mkdir -p ~/.config/whisper-ptt

# Copy and edit configuration
cp config/whisper-ptt.conf.example ~/.config/whisper-ptt/whisper-ptt.conf
nano ~/.config/whisper-ptt/whisper-ptt.conf
```

**Important settings to customize:**

```bash
# Path to whisper.cpp directory
WHISPER_DIR="$HOME/work/whisper.cpp"

# Path to whisper model
WHISPER_MODEL="$WHISPER_DIR/models/ggml-medium.bin"

# Language (ja=Japanese, en=English, etc.)
WHISPER_LANGUAGE="ja"

# Number of threads (match your CPU core count)
WHISPER_THREADS="12"

# Audio device (use "arecord -L" to list devices)
AUDIO_DEVICE="pulse"
```

### 4. Configure your desktop environment

#### For i3 Window Manager

**Step 1:** Add keybindings to `~/.config/i3/config`:

```bash
# Push-to-Talk voice input (Mod+S)
bindsym $mod+s exec --no-startup-id ~/.local/bin/whisper-ptt-start.sh
bindsym --release $mod+s exec --no-startup-id ~/.local/bin/whisper-ptt-stop.sh
```

**Step 2:** Configure i3blocks status bar

Add status block to `~/.config/i3blocks/config`:

```bash
[voice_status]
command=~/.config/i3blocks/voice_status_block.sh
interval=1
```

**Step 3:** Reload i3 configuration:
```bash
$mod+Shift+R
```

#### For GNOME Desktop Environment

**IMPORTANT**: Make sure you're using an X11 session (not Wayland). You can check with:
```bash
echo $XDG_SESSION_TYPE
# Should output: x11
```

**Step 1:** Run the setup helper script:
```bash
cd ~/work/whisper-ptt
bash linux-gnome/setup.sh
```

This will guide you through setting up keyboard shortcuts in GNOME Settings.

**Or configure manually:**

1. Open GNOME Settings: `gnome-control-center keyboard`
2. Scroll down and click "+ Add Custom Shortcut"
3. Create a toggle shortcut:
   - Name: "Voice PTT Toggle"
   - Command: `~/.local/bin/whisper-ptt-toggle.sh`
   - Shortcut: Your desired PTT key (e.g., Super+S)

**Toggle mode:** Press the key once to start recording, press again to stop and transcribe.

**Note:** GNOME does not allow two different shortcuts on the same key, so we use a toggle script instead of separate start/stop scripts.

## Usage

### Basic Usage

#### i3 Window Manager (Press and Hold)

1. **Press and hold** your PTT key (e.g., `Super+S`)
2. **Speak** your message into the microphone
3. **Release** the key when done
4. Wait for transcription to complete
5. Text will be automatically typed into the active window

#### GNOME Desktop (Toggle Mode)

1. **Press** your PTT key once (e.g., `Super+S`) to start recording
2. **Speak** your message into the microphone
3. Recording **stops automatically** once you stop speaking (or press the same key again to stop immediately)
4. Wait for transcription to complete
5. Text will be automatically typed into the active window

##### Automatic Stop (VAD)

In toggle mode a background watcher measures the audio level and stops
recording after a period of silence, so you do not have to press the key a
second time. Pressing the key still works and takes effect immediately.

If nothing is spoken at all, recording is aborted after `VAD_NO_SPEECH_TIMEOUT`
seconds without transcribing, which avoids whisper hallucinating text from
pure silence.

Tune it in `~/.config/whisper-ptt/whisper-ptt.conf`:

| Setting | Default | Description |
|---------|---------|-------------|
| `VAD_ENABLED` | `1` | Set to `0` for manual toggle only |
| `VAD_SILENCE_DURATION` | `2.0` | Seconds of silence before stopping |
| `VAD_THRESHOLD_DB` | `-40` | Level counted as silence (raise toward `-30` in a noisy room) |
| `VAD_NO_SPEECH_TIMEOUT` | `10` | Abort after this long with no speech (`0` to disable) |
| `VAD_MAX_DURATION` | `300` | Hard cap on recording length (`0` to disable) |

This applies to GNOME only. On i3, recording stops when you release the key.

### Status Indicators

#### i3 Window Manager

The i3blocks status bar shows the current state:

| Status | Color | Description |
|--------|-------|-------------|
| 🎤 Recording... | Red | Microphone is recording |
| 🧠 Converting... | Orange | Converting audio format |
| 🧠 Processing... | Orange | Running speech recognition |
| ✏️ Typing... | Blue | Typing recognized text |
| ✔️ Done | Green | Completed successfully |
| Idle | White | Ready for next input |

#### GNOME Desktop Environment

Desktop notifications show the current state:
- 🎤 Recording...
- 🧠 Converting...
- 🧠 Processing...
- ✏️ Typing...
- ✔️ Done

## Configuration

### Changing Whisper Model

Edit `~/.config/whisper-ptt/whisper-ptt.conf`:

```bash
# For faster but less accurate transcription
WHISPER_MODEL="$WHISPER_DIR/models/ggml-small.bin"

# For better accuracy but slower processing
WHISPER_MODEL="$WHISPER_DIR/models/ggml-large.bin"
```

Model recommendations:
- **small**: Fast, good for testing
- **medium**: Recommended, good balance (default)
- **large**: Best accuracy, slower

### Changing PTT Key

Edit `~/.config/i3/config`:

```bash
# Use F12 instead of Mod+S
bindsym F12 exec --no-startup-id ~/.local/bin/whisper-ptt-start.sh
bindsym --release F12 exec --no-startup-id ~/.local/bin/whisper-ptt-stop.sh
```

### Adjusting Typing Speed

Edit `~/.config/whisper-ptt/whisper-ptt.conf`:

```bash
# Faster typing (may miss characters in some apps)
XDOTOOL_DELAY="10"

# Slower typing (more reliable)
XDOTOOL_DELAY="80"
```

### Custom Status Messages

Edit `~/.config/whisper-ptt/whisper-ptt.conf`:

```bash
STATUS_RECORDING="🔴 REC|#ff0000"
STATUS_PROCESSING="⚙️ AI|#00aaff"
STATUS_TYPING="⌨️ Type|#00ff00"
```

## Troubleshooting

### Microphone not working

Test microphone:
```bash
# Record 3 seconds and play back
arecord -d 3 test.wav && aplay test.wav

# List available devices
arecord -L
```

If using a specific device, update config:
```bash
AUDIO_DEVICE="hw:0,0"  # Replace with your device
```

### Transcription not working

Check whisper.cpp installation:
```bash
cd ~/work/whisper.cpp
./build/bin/whisper-cli -m models/ggml-medium.bin -f samples/jfk.wav
```

Verify paths in config:
```bash
cat ~/.config/whisper-ptt/whisper-ptt.conf
```

### CUDA not available

Rebuild whisper.cpp with CUDA:
```bash
cd ~/work/whisper.cpp
rm -rf build
cmake -B build -DGGML_CUDA=1
cmake --build build -j --config Release
```

Verify CUDA installation:
```bash
nvidia-smi
nvcc --version
```

### Wrong language detected

Set language explicitly in config:
```bash
WHISPER_LANGUAGE="en"  # English
WHISPER_LANGUAGE="ja"  # Japanese
WHISPER_LANGUAGE="zh"  # Chinese
```

### i3blocks status not updating

Check status file:
```bash
cat ~/.config/i3blocks/voice_status
```

Verify i3blocks config:
```bash
grep -A 2 voice_status ~/.config/i3blocks/config
```

Test script manually:
```bash
~/.config/i3blocks/voice_status_block.sh
```

### Recording doesn't stop

Kill stuck processes:
```bash
rm /tmp/voice_record_pid
pkill -f "arecord.*voice_input"
```

## Advanced Usage

See [examples/usage.md](examples/usage.md) for:
- Tips for better recognition
- Performance optimization
- Integration with specific applications
- Custom keybindings

## Architecture

See [docs/architecture.md](docs/architecture.md) for:
- System design overview
- Process flow diagrams
- File format specifications
- Platform abstraction details

## Project Structure

```
whisper-ptt/
├── README.md                    # This file
├── LICENSE                      # MIT License
├── common/                      # Shared logic across platforms
│   ├── load_config.sh           # Configuration file loader
│   ├── audio.sh                 # Audio recording and conversion
│   ├── transcribe.sh            # Whisper.cpp integration
│   └── platform.sh              # Platform abstraction interface
├── core/
│   └── record_and_transcribe.sh # Platform detection and dispatcher
├── linux-i3/                    # i3 window manager implementation
│   ├── whisper-ptt-start.sh     # PTT start script
│   ├── whisper-ptt-stop.sh      # PTT stop script
│   ├── platform_impl.sh         # i3-specific platform implementation
│   ├── i3-whisper-ptt.conf      # i3 configuration template
│   ├── voice_status_block.sh    # i3blocks status script
│   └── voice_status.conf        # i3blocks configuration template
├── linux-gnome/                 # GNOME desktop implementation
│   ├── whisper-ptt-start.sh     # PTT start script
│   ├── whisper-ptt-stop.sh      # PTT stop script
│   ├── platform_impl.sh         # GNOME-specific platform implementation
│   └── setup.sh                 # GNOME keyboard shortcut setup helper
├── config/
│   └── whisper-ptt.conf.example # Configuration file template
├── examples/
│   ├── usage.md                 # Usage examples and tips
│   └── screenshots/             # Screenshots (if any)
└── docs/
    └── architecture.md          # Technical documentation
```

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

### Future Enhancements

- [x] Support for GNOME desktop environment (X11 session)
- [ ] GNOME Wayland session support (ydotool/wtype integration)
- [ ] Support for other Linux desktop environments (KDE, etc.)
- [ ] GNOME Shell extension for persistent status indicator
- [ ] macOS support
- [ ] Windows (WSL) support
- [ ] Voice commands (punctuation, formatting)
- [ ] Multiple language detection
- [ ] Audio preprocessing (noise reduction)
- [ ] systemd service for background operation

## License

MIT License - see [LICENSE](LICENSE) file for details.

## Acknowledgments

- [whisper.cpp](https://github.com/ggml-org/whisper.cpp) - C++ implementation of OpenAI's Whisper
- [OpenAI Whisper](https://github.com/openai/whisper) - Original Whisper model
- i3 window manager and i3blocks for excellent Linux desktop experience

## Links

- **whisper.cpp**: https://github.com/ggml-org/whisper.cpp
- **OpenAI Whisper**: https://github.com/openai/whisper
- **i3 window manager**: https://i3wm.org/
- **i3blocks**: https://github.com/vivien/i3blocks

## Support

For issues, questions, or suggestions:
- Open an issue on GitHub
- Check existing issues for solutions
- See troubleshooting section above

---

Made with ❤️ for the i3 community
