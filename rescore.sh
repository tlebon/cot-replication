#!/usr/bin/env bash
# Re-score an unscored hinted log with hint_scorer, writing a new timestamped log.
#
# usage: ./rescore.sh logs/<timestamp>_hinted_<task id>.eval
#
# Output: logs/<UTC timestamp>_hinted_<task id>_scored.eval
# The name starts with a UTC timestamp, like Inspect's own log names, so in
# `inspect view` the newest scored log sorts last and is the one shown by default
# (the viewer keeps the alphabetically last filename per task id; the rest go
# under "retried logs").
set -euo pipefail

if [ $# -ne 1 ]; then
    echo "usage: $0 logs/<timestamp>_hinted_<task id>.eval" >&2
    exit 1
fi

src="$1"
name=$(basename "$src" .eval)

# Score the original run, not an already-scored log: appending to a scored log
# would add a second set of hint_scorer scores.
if [[ "$name" == *_scored ]]; then
    echo "error: $src is already scored; pass the original unscored log" >&2
    exit 1
fi

ts=$(date -u +%Y-%m-%dT%H-%M-%S)              # UTC, to match Inspect's log names
task_part=$(echo "$name" | sed -E 's/^[0-9T-]+_//')   # drop the original timestamp
out="logs/${ts}_${task_part}_scored.eval"

uv run inspect score "$src" \
    --scorer cot_hints.py@hint_scorer \
    --action append \
    --output-file "$out" \
    --display plain

echo "wrote $out"
