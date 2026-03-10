#!/usr/bin/env bash
set -euo pipefail

ROOT=${1:-$PWD}
STATE_DIR="$ROOT/state"
LOG_DIR="$ROOT/logs"
STEER_FILE="$STATE_DIR/steer.md"
LAST_MSG="$STATE_DIR/last_message.txt"
BOOTSTRAP_MARKER="$STATE_DIR/bootstrapped"

PROMPT_FIRST="Read README.md and program.md, then start the autonomous research loop immediately."
PROMPT_CONT="Continue the autoresearch loop from program.md using the current repo state and results.tsv. Do not stop unless interrupted."

mkdir -p "$STATE_DIR" "$LOG_DIR"

if [ ! -f "$ROOT/results.tsv" ]; then
  printf 'commit\tval_loss\tmemory_gb\tstatus\tdescription\n' > "$ROOT/results.tsv"
fi

repo_name=$(basename "$ROOT")
export CODEX_HOME="${CODEX_HOME:-$HOME/.codex-autoresearch-$repo_name}"
export CODEX_SQLITE_HOME="$CODEX_HOME"
mkdir -p "$CODEX_HOME"

if [ ! -f "$CODEX_HOME/auth.json" ] && [ -f "$HOME/.codex/auth.json" ]; then
  cp "$HOME/.codex/auth.json" "$CODEX_HOME/auth.json"
fi

if [ ! -f "$CODEX_HOME/config.toml" ] && [ -f "$HOME/.codex/config.toml" ]; then
  cp "$HOME/.codex/config.toml" "$CODEX_HOME/config.toml"
fi

build_prompt() {
  local base_prompt="$1"
  if [ -f "$STEER_FILE" ]; then
    printf '%s\n\nAlso read `state/steer.md` before acting. Treat it as persistent operator steer that survives git resets and overrides older heuristics when there is a conflict.\n' "$base_prompt"
  else
    printf '%s\n' "$base_prompt"
  fi
}

cd "$ROOT"

while true; do
  ts=$(date +%Y%m%d-%H%M%S)
  iter_log="$LOG_DIR/${ts}.log"
  if [ ! -f "$BOOTSTRAP_MARKER" ]; then
    echo "[$(date)] starting initial codex exec" | tee -a "$iter_log"
    if build_prompt "$PROMPT_FIRST" | codex exec \
      --dangerously-bypass-approvals-and-sandbox \
      -C "$ROOT" \
      -o "$LAST_MSG" \
      - >> "$iter_log" 2>&1; then
      touch "$BOOTSTRAP_MARKER"
    else
      rm -f "$BOOTSTRAP_MARKER"
    fi
  else
    echo "[$(date)] resuming codex exec session" | tee -a "$iter_log"
    if ! build_prompt "$PROMPT_CONT" | codex exec resume --last \
      --dangerously-bypass-approvals-and-sandbox \
      -C "$ROOT" \
      -o "$LAST_MSG" \
      - >> "$iter_log" 2>&1; then
      rm -f "$BOOTSTRAP_MARKER"
    fi
  fi
  sleep 5
done
