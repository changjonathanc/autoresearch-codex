#!/usr/bin/env bash
set -euo pipefail

SESSION_NAME=${1:-autoresearch-codex}

tmux kill-session -t "$SESSION_NAME" 2>/dev/null || true
echo "stopped tmux session: $SESSION_NAME"
