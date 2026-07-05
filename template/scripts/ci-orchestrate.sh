#!/usr/bin/env bash
# Headless pipeline runner for CI or cron.
#
# Usage:
#   ./scripts/ci-orchestrate.sh "add rate limiting to the public API"
#   MODE=plan ./scripts/ci-orchestrate.sh "..."   # plan only, no code changes
#
# Requires: claude CLI authenticated (ANTHROPIC_API_KEY or claude login).
set -euo pipefail

GOAL="${1:?usage: ci-orchestrate.sh \"<goal>\"}"
MODE="${MODE:-full}"
MAX_TURNS="${MAX_TURNS:-120}"
OUT_DIR="${OUT_DIR:-./pipeline-artifacts}"
mkdir -p "$OUT_DIR"

if [ "$MODE" = "plan" ]; then
  PROMPT="Dispatch the planner agent for this goal and stop after the plan is written: $GOAL"
  ALLOWED="Read,Grep,Glob,Write,Task,Bash(git status:*),Bash(git log:*),Bash(git diff:*)"
else
  PROMPT="/orchestrate $GOAL"
  ALLOWED="Read,Grep,Glob,Edit,Write,Task,Bash"
fi

claude -p "$PROMPT" \
  --output-format stream-json \
  --max-turns "$MAX_TURNS" \
  --permission-mode acceptEdits \
  --allowedTools "$ALLOWED" \
  | tee "$OUT_DIR/run.stream.jsonl" \
  | { command -v jq >/dev/null 2>&1 && jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="text") | .text' || cat; }

# Surface the durable artifacts CI should archive.
echo "--- artifacts ---"
ls -1 docs/pipeline/PLAN.md docs/pipeline/handoffs/ 2>/dev/null || true

# Fail CI if the verifier left a completion block.
if [ -f .claude/state/BLOCK_COMPLETION ]; then
  echo "PIPELINE FAILED — verifier block:" >&2
  cat .claude/state/BLOCK_COMPLETION >&2
  exit 1
fi
echo "PIPELINE OK"
