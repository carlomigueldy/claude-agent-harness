#!/usr/bin/env bash
# SubagentStop: append an audit line per finished subagent. Never blocks.
set -u
input=$(cat)
dir="${CLAUDE_PROJECT_DIR:-.}/.claude/state"
mkdir -p "$dir"
ts=$(date -u +%Y-%m-%dT%H:%M:%SZ)
if command -v jq >/dev/null 2>&1; then
  printf '%s' "$input" | jq -c --arg ts "$ts" '{ts:$ts, event:(.hook_event_name // "SubagentStop"), agent:(.agent_type // .agent_name // "unknown"), session:(.session_id // "")}' >> "$dir/agent-audit.jsonl" 2>/dev/null
else
  printf '{"ts":"%s","event":"SubagentStop"}\n' "$ts" >> "$dir/agent-audit.jsonl"
fi
exit 0
