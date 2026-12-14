#!/usr/bin/env bash
set -u

# sleepwatcher runs scripts in a minimal launchd environment where
# blueutil is not on the PATH. Pin the PATH explicitly.
PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export PATH

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/sleepwatcher"
mkdir -p "$STATE_DIR"

CONNECTED_FILE="$STATE_DIR/connected-devices.txt"

# Save connected devices (never let a blueutil hiccup abort the script,
# otherwise Bluetooth would not be disabled)
{ blueutil --connected 2>/dev/null || true; } | cut -d, -f1 | cut -d' ' -f2 > "$CONNECTED_FILE"

# Disable Bluetooth
blueutil --power 0