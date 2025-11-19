#!/usr/bin/env sh
#
# voice_status_block.sh
# i3blocks script to display whisper-ptt status
#
# This script reads the status file and outputs in i3blocks format:
# - Line 1: full_text (displayed when enough space)
# - Line 2: short_text (displayed when space is limited)
# - Line 3: color (hex format #RRGGBB)
#
# Status file format: "Text|Color"
# Example: "🎤 Recording...|#ff4444"
#

# Load configuration
CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/whisper-ptt/whisper-ptt.conf"
if [ -f "$CONFIG_FILE" ]; then
    # shellcheck source=/dev/null
    . "$CONFIG_FILE"
else
    # Fallback to default status file location
    STATUS_FILE="${STATUS_FILE:-$HOME/.config/i3blocks/voice_status}"
fi

# Default color if not specified in status file
default_color=${default_color:-#FFFFFF}

# Exit if status file doesn't exist
[ -f "$STATUS_FILE" ] || exit 0

# Read status file
line=$(cat "$STATUS_FILE")

# Parse "text|color" format
text=${line%%|*}
color=${line#*|}

# Use default color if no color specified or no delimiter found
if [ "$color" = "$text" ] || [ -z "$color" ]; then
    color="$default_color"
fi

# Output in i3blocks format
# Line 1: full_text
# Line 2: short_text (same as full_text in this case)
# Line 3: color
printf "%s\n%s\n%s\n" "$text" "$text" "$color"
