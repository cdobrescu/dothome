#!/usr/bin/env bash

set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/sleepwatcher"

SLEEP_SCRIPT="$CONFIG_DIR/sleep.sh"
WAKE_SCRIPT="$CONFIG_DIR/wake.sh"

PLIST="$(find "$HOME/Library/LaunchAgents" \
    -maxdepth 1 \
    -name '*.sleepwatcher.plist' \
    -print -quit)"

fail() { echo "FAIL: $1"; exit 1; }

ok() { echo "PASS: $1"; }

[[ -n "$PLIST" ]] || fail "No sleepwatcher plist found in $HOME/Library/LaunchAgents"

[[ -x "$SLEEP_SCRIPT" ]] || fail "Missing executable sleep script: $SLEEP_SCRIPT"

[[ -x "$WAKE_SCRIPT" ]] || fail "Missing executable wake script: $WAKE_SCRIPT"

for dir in sleep.d wake.d; do
    [[ -d "$CONFIG_DIR/$dir" ]] || fail "Missing hooks directory: $CONFIG_DIR/$dir"

    for hook in "$CONFIG_DIR/$dir"/*; do
        [[ -f "$hook" ]] || continue
        [[ -x "$hook" ]] || fail "Hook not executable: $hook"
        bash -n "$hook" || fail "Hook has syntax errors: $hook"
    done
done

bash -n "$SLEEP_SCRIPT"
bash -n "$WAKE_SCRIPT"
ok "Sleep & wake scripts exist and are valid"

AGENT_LABEL="$(plutil -extract Label raw -o - "$PLIST")"

SW_BIN="$(plutil -extract ProgramArguments.0 raw -o - "$PLIST")"

[[ -x "$SW_BIN" ]] || fail "Configured binary not executable: $SW_BIN"

plutil -lint "$PLIST" >/dev/null || fail "Sleepwatcher plist is invalid: $PLIST"

SLEEP_ARG="$(plutil -extract ProgramArguments.2 raw -o - "$PLIST")"
WAKE_ARG="$(plutil -extract ProgramArguments.4 raw -o - "$PLIST")"

[[ "$SLEEP_ARG" == "$SLEEP_SCRIPT" ]] || fail "Plist sleep path mismatch: expected $SLEEP_SCRIPT, got $SLEEP_ARG"

[[ "$WAKE_ARG" == "$WAKE_SCRIPT" ]] || fail "Plist wake path mismatch: expected $WAKE_SCRIPT, got $WAKE_ARG"

ok "Plist points at the correct sleep & wake scripts"

# Query the service directly; piping launchctl output into grep -q races
# with SIGPIPE under `set -o pipefail` and reports false negatives.
if launchctl print "gui/$(id -u)/$AGENT_LABEL" >/dev/null 2>&1; then
    ok "LaunchAgent is loaded"
else
    fail "LaunchAgent is not loaded: $AGENT_LABEL"
fi

if command -v blueutil >/dev/null 2>&1; then
    ok "blueutil is installed"
else
    fail "blueutil is not installed or not in PATH"
fi

echo
echo "SleepWatcher health check passed."
