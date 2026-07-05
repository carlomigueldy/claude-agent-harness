---
description: Run the full multi-agent delivery pipeline for a goal
argument-hint: <goal, e.g. "add rate limiting to the public API">
---

## Context

- Branch: !`git branch --show-current`
- Working tree: !`git status --porcelain | head -20`
- Pipeline state: !`cat .claude/state/pipeline.md 2>/dev/null || echo "no pipeline in progress"`

## Goal

$ARGUMENTS

## Your job (orchestrator)

Run the pipeline defined in CLAUDE.md. Follow the `orchestration-protocol`
skill for handoff contracts and state management.

1. **Init** — create/reset `.claude/state/pipeline.md` with the six-phase
   checklist and this goal. If a pipeline is already in progress, ask the
   user whether to resume or restart before touching anything.
2. **Plan** — dispatch `planner` with the goal. If the plan contains
   "Decisions needing human sign-off", STOP and ask the user via those
   exact decisions before phase 3.
3. **Implement** — dispatch one `implementer` per plan task. Launch
   independent tasks in a single message so they run in parallel; feed
   dependent tasks their predecessors' handoffs.
4. **Test** — dispatch `test-engineer`. Production bugs found go back to
   an `implementer`, then re-test.
5. **Review** — dispatch `code-reviewer` AND `security-auditor` in one
   message (parallel). Route findings: BLOCKER/MAJOR → implementer →
   re-review. Max 3 cycles, then escalate to the user.
6. **Verify** — dispatch `verifier`. On FAIL, route back per its report and
   re-verify. Never skip.
7. **Document** — dispatch `docs-writer`.
8. **Close** — update `.claude/state/pipeline.md`, then report: goal,
   phases completed, files changed (`git diff --stat`), verdicts, and
   anything waived or escalated.

Tick each phase in `.claude/state/pipeline.md` as it completes. Do not
implement, test, or review anything yourself.
