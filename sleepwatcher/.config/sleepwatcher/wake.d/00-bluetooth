#!/usr/bin/env bash
set -u

# sleepwatcher runs scripts in a minimal launchd environment where
# blueutil is not on the PATH. Pin the PATH explicitly.
PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export PATH

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/sleepwatcher"
CONNECTED_FILE="$STATE_DIR/connected-devices.txt"

# Enable Bluetooth
blueutil --power 1

[[ -f "$CONNECTED_FILE" ]] || exit 0

while read -r mac; do
    [[ -n "$mac" ]] || continue

    for _ in 1 2 3; do
        blueutil --connect "$mac" && break
        sleep 2
    done
done < "$CONNECTED_FILE"