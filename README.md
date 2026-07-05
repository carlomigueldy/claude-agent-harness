# Claude Agent Harness

Multi-agent orchestration for Claude Code that produces production-ready
output. The main session acts as **orchestrator** and delegates to seven
specialized subagents through a gated pipeline:

```
plan → implement (parallel) → test → review ∥ security-audit → verify → document
```

Nothing "completes" until the release verifier passes — enforced by a
`TaskCompleted` hook, not just instructions.

## Two ways to use it

### A. Repo template (strongest adherence)

Copy the contents of `template/` into your project root:

```bash
cp -r template/. /path/to/your/project/
```

You get:

| Path | What it does |
|------|--------------|
| `CLAUDE.md` | Orchestrator playbook: pipeline, delegation rules, gates |
| `.claude/agents/` | 7 subagents: planner, implementer, test-engineer, code-reviewer, security-auditor, verifier, docs-writer |
| `.claude/commands/` | `/orchestrate`, `/ship`, `/parallel-review`, `/pipeline-status` |
| `.claude/skills/` | `orchestration-protocol` (handoff/state contracts + templates), `production-standards` (definition of done) |
| `.claude/hooks/` | 5 enforcement hooks (see below) |
| `.claude/settings.json` | Permissions (allow/ask/deny), hook wiring, orchestrator output style |
| `.claude/output-styles/orchestrator.md` | Terse delivery-lead reporting style |
| `.mcp.json` | Project MCP servers (memory + GitHub; edit to taste) |
| `scripts/ci-orchestrate.sh` | Headless pipeline runner (`claude -p`, stream-json) |
| `.github/workflows/claude-pipeline.yml` | PR review + manual full-pipeline via claude-code-action |

Then in Claude Code:

```
/orchestrate add rate limiting to the public API
/pipeline-status
/ship
```

### B. Plugin (portable across projects)

This repo doubles as a plugin marketplace (`.claude-plugin/marketplace.json`):

```bash
claude
/plugin marketplace add <path-or-git-url-of-this-repo>
/plugin install agent-harness
```

The plugin bundles the same agents, commands, skills, and hooks
(`${CLAUDE_PLUGIN_ROOT}`-relative). The repo template's `CLAUDE.md` and
`settings.json` permissions are project-level concerns, so for the full
experience combine the plugin with a short project `CLAUDE.md` pointing at
the pipeline.

## Enforcement hooks

| Hook | Event | Effect |
|------|-------|--------|
| `block-dangerous.sh` | PreToolUse (Bash) | Denies force-push, push to main, `rm -rf /~`, `curl \| sh`, chmod 777, hard resets |
| `post-edit-quality.sh` | PostToolUse (Edit\|Write) | Syntax/lint gate per file (jq, py_compile+ruff, eslint, gofmt, bash -n); exit 2 feeds findings back to Claude |
| `session-context.sh` | SessionStart | Injects branch, dirty count, pipeline state, and any verifier block |
| `subagent-audit.sh` | SubagentStop | Append-only audit log at `.claude/state/agent-audit.jsonl` |
| `gate-task-completion.sh` | TaskCompleted | Blocks completing tasks while `.claude/state/BLOCK_COMPLETION` exists (written by verifier on FAIL, removed on PASS) |

Hooks need `bash` and ideally `jq` (they degrade to python3 without it).
On Windows, run inside WSL or Git Bash.

## Headless / CI

```bash
./scripts/ci-orchestrate.sh "your goal"          # full pipeline
MODE=plan ./scripts/ci-orchestrate.sh "your goal" # plan only
```

Exits non-zero if the verifier left a completion block, so CI fails
honestly. The GitHub workflow runs `/parallel-review` on PRs and the full
pipeline on manual dispatch (set `ANTHROPIC_API_KEY` secret).

## Customizing

- Models: agents use `opus` for judgment-heavy roles (planner, reviewer,
  auditor), `inherit` for builders, `haiku` for docs. Edit frontmatter.
- Quality bar: edit `skills/production-standards/SKILL.md`.
- Pipeline shape: edit `CLAUDE.md` + `commands/orchestrate.md` (e.g. drop
  the docs phase, add a migration phase).
- Guardrails: extend the regex list in `block-dangerous.sh` and the
  per-language cases in `post-edit-quality.sh`.

## Design notes

- The orchestrator never edits code; context stays small and decisions
  stay auditable.
- Subagents communicate only through durable handoff files
  (`docs/pipeline/handoffs/`) — restartable after a crash or compaction.
- Review and audit run in parallel; independent implement tasks run in
  parallel (dispatched in a single message).
- The verifier re-runs everything from scratch and is the only writer of
  the completion block. Trust nothing, verify everything.
