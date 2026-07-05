#!/usr/bin/env bash
# SessionStart: inject repo + pipeline state so the orchestrator resumes cleanly.
set -u
root="${CLAUDE_PROJECT_DIR:-.}"
branch=$(git -C "$root" branch --show-current 2>/dev/null || echo "n/a")
dirty=$(git -C "$root" status --porcelain 2>/dev/null | wc -l | tr -d ' ')
pipeline=$(cat "$root/.claude/state/pipeline.md" 2>/dev/null | head -30 || true)
block=$(cat "$root/.claude/state/BLOCK_COMPLETION" 2>/dev/null || true)

ctx="[harness] branch=$branch dirty_files=$dirty"
[ -n "$pipeline" ] && ctx="$ctx
--- pipeline state ---
$pipeline"
[ -n "$block" ] && ctx="$ctx
--- COMPLETION BLOCKED ---
$block"

if command -v jq >/dev/null 2>&1; then
  jq -n --arg ctx "$ctx" '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:$ctx}}'
else
  python3 -c 'import json,sys; print(json.dumps({"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":sys.argv[1]}}))' "$ctx"
fi
exit 0
