---
name: production-standards
description: >-
  Definition of done and engineering quality bar for all pipeline output.
  Load when implementing, reviewing, verifying, or deciding whether work
  is ship-ready.
---

# Production standards — definition of done

Work is DONE only when all of the following hold. "Mostly" is not done.

## Code

- Compiles/builds with zero errors and zero new warnings.
- Errors handled at every external boundary (I/O, network, user input,
  subprocess). No swallowed exceptions; failures are logged with context.
- No secrets, credentials, or tokens anywhere in the diff — including
  tests, fixtures, and comments.
- No dead code, debug prints, commented-out blocks, or TODOs on shipped
  paths (file an issue or a plan task instead).
- Follows the repository's existing conventions over personal preference.

## Tests

- Every acceptance criterion maps to at least one test that fails on
  regression.
- New code paths: happy path + at least one boundary + at least one error
  path.
- Full suite green. No skipped/quarantined tests without an orchestrator-
  recorded waiver.

## Review

- Zero BLOCKER findings. Zero MAJOR findings without a recorded waiver.

## Delivery

- Conventional commit messages (`feat:`, `fix:`, `refactor:`, `chore:`,
  `docs:`, `test:`); subject ≤72 chars, imperative mood.
- CHANGELOG updated for user-visible changes.
- Docs match shipped behavior exactly.

## Explicitly forbidden

- Weakening a test, assertion, or lint rule to get green.
- Force-push, direct push to main, or history rewrites.
- Adding dependencies without noting them in the plan or a deviation.
