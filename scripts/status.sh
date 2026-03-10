#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
SESSION_NAME=${1:-autoresearch-codex}

cd "$ROOT"

echo "repo: $ROOT"
echo "branch: $(git branch --show-current 2>/dev/null || echo none)"
echo "head: $(git rev-parse --short HEAD 2>/dev/null || echo none)"
echo

echo "tmux:"
tmux has-session -t "$SESSION_NAME" 2>/dev/null && echo "  session $SESSION_NAME is running" || echo "  session $SESSION_NAME is not running"
echo

echo "results:"
if [ -f results.tsv ]; then
  tail -n 10 results.tsv
else
  echo "  results.tsv not created yet"
fi
echo

echo "latest loop log:"
latest_log=$(ls -t logs/*.log 2>/dev/null | head -n 1 || true)
if [ -n "${latest_log:-}" ]; then
  echo "  $latest_log"
  tail -n 20 "$latest_log"
else
  echo "  no logs yet"
fi
