---
description: Final gate + docs + commit preparation for the current pipeline
argument-hint: [optional release note focus]
---

## Context

- Branch: !`git branch --show-current`
- Diff shape: !`git diff --stat HEAD | tail -5`
- Pipeline state: !`cat .claude/state/pipeline.md 2>/dev/null || echo "no pipeline state"`
- Completion block: !`cat .claude/state/BLOCK_COMPLETION 2>/dev/null || echo "none"`

## Your job (orchestrator)

$ARGUMENTS

1. If a completion block exists above, resolve it first (route back through
   the pipeline) — do not proceed.
2. Dispatch `verifier`. Only continue on PASS.
3. Dispatch `docs-writer` for README/CHANGELOG updates.
4. Stage and commit with a conventional commit message derived from the
   plan (`feat:`/`fix:`/...), body listing key changes and any waivers.
   One commit per logical change; do NOT push.
5. Report: commit hash(es), verification evidence summary, and suggested
   PR title + description the user can paste.
