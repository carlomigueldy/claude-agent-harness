---
description: Report current pipeline phase, gates, and outstanding work
---

## Context

- State: !`cat .claude/state/pipeline.md 2>/dev/null || echo "no pipeline in progress"`
- Handoffs: !`ls -1 docs/pipeline/handoffs/ 2>/dev/null || echo "none"`
- Completion block: !`cat .claude/state/BLOCK_COMPLETION 2>/dev/null || echo "none"`
- Recent agent activity: !`tail -5 .claude/state/agent-audit.jsonl 2>/dev/null || echo "none"`

Summarize in ≤15 lines: current phase, gates passed/failed, outstanding
findings, and the single next action. Read individual handoff files only
if the state file is ambiguous.
