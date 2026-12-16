#!/usr/bin/env bash
set -u

# sleepwatcher runs scripts in a minimal launchd environment where
# blueutil is not on the PATH. Pin the PATH explicitly.
PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export PATH

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/sleepwatcher"
HOOKS_DIR="$CONFIG_DIR/sleep.d"

[[ -d "$HOOKS_DIR" ]] || exit 0

# Hooks are grouped by their prefix (the part of the filename before the
# first '-'): every hook in a group runs in parallel, and groups run one
# after another in ascending order (00 before 01, ...).

shopt -s nullglob

groups=()
while IFS= read -r prefix; do
    [[ -n "$prefix" ]] && groups+=("$prefix")
done < <(
    for hook in "$HOOKS_DIR"/*; do
        [[ -f "$hook" ]] || continue
        printf '%s\n' "${hook##*/}"
    done | cut -d- -f1 | sort -u
)

status=0
for group in ${groups[@]+"${groups[@]}"}; do
    pids=()
    for hook in "$HOOKS_DIR/$group"-* "$HOOKS_DIR/$group"; do
        [[ -f "$hook" && -x "$hook" ]] || continue
        "$hook" &
        pids+=("$!")
    done
    for pid in ${pids[@]+"${pids[@]}"}; do
        wait "$pid" || status=1
    done
done

exit "$status"