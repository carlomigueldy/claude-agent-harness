---
name: orchestration-protocol
description: >-
  The coordination contract for the multi-agent pipeline: handoff format,
  state files, severity taxonomy, and re-dispatch rules. Load whenever
  orchestrating subagents, writing or reading handoffs, or managing
  pipeline state.
---

# Orchestration protocol

## State files

| File | Owner | Purpose |
|------|-------|---------|
| `docs/pipeline/PLAN.md` | planner | Plan of record (template: `templates/plan-template.md`) |
| `docs/pipeline/handoffs/<task-id>-<agent>.md` | each subagent | Durable handoff per completed task (template: `templates/handoff-template.md`) |
| `.claude/state/pipeline.md` | orchestrator | Phase checklist + goal |
| `.claude/state/BLOCK_COMPLETION` | verifier | Existence blocks TaskCompleted via hook; contains failure reason |
| `.claude/state/agent-audit.jsonl` | hooks | Append-only audit log; never edit |

## Handoff contract

Every subagent that changes files writes a handoff before returning.
A handoff MUST contain: task id, agent name, files touched, what was done,
deviations from plan (or "none"), commands run with results, and open
concerns. Subagents share no memory — if it is not in the handoff or the
final response, it did not happen.

## Severity taxonomy (reviews and audits)

- **BLOCKER** — pipeline stops; must be fixed, cannot be waived.
- **MAJOR** — fix before ship, or orchestrator records an explicit waiver
  with reason in `.claude/state/pipeline.md`.
- **MINOR** — fix if cheap; otherwise log as follow-up in the final report.
- **NIT** — implementer's discretion.

## Dispatch rules

- Prompts to subagents are self-contained: goal, verbatim plan task,
  relevant handoffs pasted in, and expected output format.
- Independent subagents launch in ONE message (parallel execution).
- Re-dispatch on failure includes: the previous attempt's final response,
  what was wrong with it, and what "done" looks like. Max 3 attempts per
  task, then escalate to the user.
- Review cycle limit: 3 rounds of review → fix → re-review, then escalate.

## Phase gates

A phase is complete only when its exit criteria from CLAUDE.md hold AND
the orchestrator has ticked it in `.claude/state/pipeline.md` with a
one-line evidence note (e.g. "verify: PASS, 214/214 tests").
