---
description: Run code review and security audit concurrently on the current diff
argument-hint: [diff range, default main...HEAD]
---

## Context

- Diff range: $1 (default `main...HEAD` if empty)
- Diff shape: !`git diff --stat main...HEAD 2>/dev/null | tail -5`

## Your job (orchestrator)

1. Dispatch `code-reviewer` and `security-auditor` in a SINGLE message so
   they run in parallel, both told the exact diff range.
2. Merge their findings into one table sorted by severity
   (BLOCKER, MAJOR, MINOR, NIT), de-duplicating overlaps.
3. Verdict: ship-ready only if zero BLOCKERs and zero unwaived MAJORs.
4. If fixes are needed, offer to dispatch an `implementer` per finding
   group, then re-run this review.
