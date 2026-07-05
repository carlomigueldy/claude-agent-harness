#!/usr/bin/env bash
# TaskCompleted: exit 2 blocks marking a task completed while the verifier
# has an outstanding failure recorded in .claude/state/BLOCK_COMPLETION.
set -u
block="${CLAUDE_PROJECT_DIR:-.}/.claude/state/BLOCK_COMPLETION"
if [ -f "$block" ]; then
  echo "Task completion blocked by verifier FAIL:" >&2
  cat "$block" >&2
  echo "Fix the failure and re-run the verifier agent (it removes this block on PASS)." >&2
  exit 2
fi
exit 0
