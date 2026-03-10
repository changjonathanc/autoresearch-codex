#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
SESSION_NAME=${1:-autoresearch-codex}

tmux has-session -t "$SESSION_NAME" 2>/dev/null && {
  echo "tmux session already exists: $SESSION_NAME"
  exit 0
}

tmux new-session -d -s "$SESSION_NAME" \
  "bash -lc 'cd \"$ROOT\" && ./scripts/run_codex_loop.sh \"$ROOT\"'"

echo "started tmux session: $SESSION_NAME"
