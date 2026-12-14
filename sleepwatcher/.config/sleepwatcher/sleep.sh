#!/usr/bin/env bash
set -u

# sleepwatcher runs scripts in a minimal launchd environment where
# blueutil is not on the PATH. Pin the PATH explicitly.
PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export PATH

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/sleepwatcher"
HOOKS_DIR="$CONFIG_DIR/sleep.d"

[[ -d "$HOOKS_DIR" ]] || exit 0

# Run each hook in lexical order (00-, 01-, 02-, ...), one after another.
status=0
for hook in "$HOOKS_DIR"/*; do
    [[ -f "$hook" && -x "$hook" ]] || continue
    "$hook" || status=1
done

exit "$status"