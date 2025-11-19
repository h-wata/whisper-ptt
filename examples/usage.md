# Usage Examples

## Basic Usage

### Starting Voice Input

1. **Press and hold** your configured PTT key (default: `Mod+S`)
2. **Speak** your message clearly into the microphone
3. **Release** the key when finished speaking
4. Wait for the transcription to complete
5. The recognized text will be automatically typed into the active window

### Monitoring Status

The i3blocks status bar shows the current state:

- 🎤 **Recording...** (Red) - Microphone is active, speak now
- 🧠 **Converting...** (Orange) - Converting audio format
- 🧠 **Processing...** (Orange) - Running speech recognition
- ✏️ **Typing...** (Blue) - Typing recognized text
- ✔️ **Done** (Green) - Operation complete
- **Idle** (White) - Ready for next input

## Common Use Cases

### 1. Dictating Text in Text Editors

```
1. Open your text editor (vim, emacs, VS Code, etc.)
2. Position cursor where you want to insert text
3. Press and hold Mod+S
4. Speak: "This is a test of voice input"
5. Release Mod+S
6. Text appears at cursor position
```

### 2. Writing Emails

```
1. Open email client and start composing
2. Click in the message body
3. Use PTT to dictate email content
4. Review and edit as needed
```

### 3. Entering Commands in Terminal

```
1. Open terminal
2. Press Mod+S and speak command
   Example: "git status"
3. Review the typed command
4. Press Enter to execute (or edit first)
```

### 4. Taking Notes During Meetings

```
1. Open note-taking app
2. Use repeated PTT inputs to add notes
3. Each press-and-release adds a new segment
4. Edit and format afterwards
```

### 5. Coding with Voice

```
1. Open your IDE
2. Position cursor in code file
3. Speak code structure or comments
   Example: "function calculate total returns"
4. Edit the transcribed text to proper syntax
```

## Tips for Best Results

### Recording Quality

- **Speak clearly** and at a normal pace
- **Use a good microphone** (headset recommended)
- **Minimize background noise**
- **Keep consistent distance** from microphone
- **Pause briefly** before and after speaking

### Window Focus Handling

whisper-ptt automatically handles window focus to ensure text is typed into the correct window:

1. **When you press PTT**, the currently active window ID is saved
2. **After transcription**, focus is restored to that saved window
3. **Modifier keys are cleared** (so Mod+S doesn't interfere with typing)

This means you can:
- Press PTT while in one window, then switch to another during processing
- The text will still be typed into the window you were using when you pressed PTT
- No need to worry about the Mod key being held down

### Handling Punctuation

Whisper.cpp automatically adds some punctuation, but you may need to:
- Speak naturally with pauses (creates periods)
- Edit punctuation manually after transcription
- Use voice commands if your language supports them

### Language-Specific Tips

#### Japanese (ja)
- Speak in complete sentences
- Natural pauses help with sentence segmentation
- Kanji conversion is automatic
- May need to edit particles manually

#### English (en)
- Clear enunciation improves accuracy
- Proper nouns may need correction
- Technical terms work better with context

### Optimal Recording Length

- **Sweet spot**: 3-10 seconds per input
- **Too short** (< 2 seconds): May not transcribe well
- **Too long** (> 30 seconds): Slower processing, harder to edit
- **Best practice**: Break long content into sentences

## Advanced Usage

### Changing Whisper Models

Edit `~/.config/whisper-ptt/whisper-ptt.conf`:

```bash
# Faster but less accurate
WHISPER_MODEL="$WHISPER_DIR/models/ggml-small.bin"

# Slower but more accurate
WHISPER_MODEL="$WHISPER_DIR/models/ggml-large.bin"
```

Model comparison:
- **tiny**: Fastest, lowest accuracy
- **base**: Fast, basic accuracy
- **small**: Good balance for testing
- **medium**: Recommended, good accuracy (default)
- **large**: Best accuracy, slower

### Adjusting Typing Speed

Edit `~/.config/whisper-ptt/whisper-ptt.conf`:

```bash
# Faster typing (some apps may miss characters)
XDOTOOL_DELAY="10"

# Slower typing (more reliable)
XDOTOOL_DELAY="80"

# Default
XDOTOOL_DELAY="40"
```

### Using Different Microphone

List available devices:
```bash
arecord -L
```

Edit config:
```bash
# Use specific hardware device
AUDIO_DEVICE="hw:0,0"

# Use default device
AUDIO_DEVICE="default"

# Use PulseAudio (recommended)
AUDIO_DEVICE="pulse"
```

### Custom PTT Key Binding

Edit `~/.config/i3/config`:

```bash
# Use F12 instead of Mod+S
bindsym F12 exec --no-startup-id ~/bin/whisper-ptt-start.sh
bindsym --release F12 exec --no-startup-id ~/bin/whisper-ptt-stop.sh

# Use Mod+V
bindsym $mod+v exec --no-startup-id ~/bin/whisper-ptt-start.sh
bindsym --release $mod+v exec --no-startup-id ~/bin/whisper-ptt-stop.sh

# Use both mouse button (Button8 = side button on many mice)
# and keyboard together
bindsym --whole-window button8 exec --no-startup-id ~/bin/whisper-ptt-start.sh
bindsym --whole-window --release button8 exec --no-startup-id ~/bin/whisper-ptt-stop.sh
```

After editing, reload i3:
```bash
$mod+Shift+R
```

### Customizing Status Messages

Edit `~/.config/whisper-ptt/whisper-ptt.conf`:

```bash
# Change text and colors
STATUS_RECORDING="🔴 REC|#ff0000"
STATUS_PROCESSING="⚙️ AI|#00aaff"
STATUS_TYPING="⌨️ Type|#00ff00"
STATUS_DONE="✅|#44dd44"
STATUS_IDLE="⏸️|#666666"
```

## Troubleshooting Common Issues

### No transcription output

**Check:**
1. Microphone is working: `arecord -d 3 test.wav && aplay test.wav`
2. Whisper.cpp is installed correctly
3. Model file exists at configured path
4. CUDA is working (for GPU acceleration)

### Text types too slowly

**Solution:**
```bash
# In whisper-ptt.conf
XDOTOOL_DELAY="10"  # Reduce delay
```

### Wrong language detected

**Solution:**
```bash
# In whisper-ptt.conf
WHISPER_LANGUAGE="en"  # or "ja", "zh", etc.
```

### Recording doesn't start

**Check:**
1. PID file: `rm /tmp/voice_record_pid`
2. i3 config syntax
3. Script permissions: `chmod +x ~/bin/whisper-ptt-*.sh`

### Status doesn't update in i3blocks

**Check:**
1. i3blocks config has `[voice_status]` block
2. Script path is correct
3. Status file exists: `cat ~/.config/i3blocks/voice_status`
4. Interval is set to 1 second

## Performance Optimization

### For faster transcription

1. **Use smaller model**: `ggml-small.bin` instead of `ggml-medium.bin`
2. **Enable CUDA**: Ensure whisper.cpp is compiled with CUDA support
3. **Increase threads**: Match your CPU core count
   ```bash
   WHISPER_THREADS="16"  # For 8-core CPU with hyperthreading
   ```
4. **Use SSD**: Store temp files on SSD instead of HDD

### For better accuracy

1. **Use larger model**: `ggml-large.bin`
2. **Better microphone**: Use headset or quality USB mic
3. **Quiet environment**: Reduce background noise
4. **Longer recordings**: Give more context (but not too long)

## Integration Examples

### With tmux/screen

Works normally - voice input types into the active pane/window.

### With Vim

```vim
" No special configuration needed
" PTT works in insert mode, types text at cursor
" In normal mode, characters are interpreted as commands
```

### With Emacs

```elisp
; No special configuration needed
; Works in any buffer where input is accepted
```

### With VS Code

Works normally in editor. Status bar may overlap with i3blocks status.

### With Firefox/Chrome

Works in text fields, textarea, and contenteditable elements.
