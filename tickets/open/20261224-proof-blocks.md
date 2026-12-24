---
title: Proof blocks from a run
created: 2026-12-24
priority: normal
assignee:
pr:
depends: [20261224-web-launch-doctor-run-cleanup]
---

## Spec

Design unit 1.4. Build `verify proof <run> [--before <run>] --out <dir>`,
as `docs/reference/design.md` says in "How evidence lands in PR Proof
blocks". It reads only `run.json` and the evidence it lists.

- One collapsed `<details>` block per journey file and project, with
  the verdict in the summary.
- Inside: the command, the host label, head and base commits, the clock
  pin, the seed, and a claims table with Base, Head and Verdict columns.
- Verdicts: fixed, now passes, still passes, regressed, still fails.
- Up to three boxed shots per block. Steps with retries and `unproven`
  claims list below the table. Media paths start with `./`.

Blocked until these land in monkey-tasks: its web lane on verify, and the PR that
removes the fixed waits from its web journeys.

## Acceptance

- [ ] Golden tests cover each verdict from a pair of fixture runs.
- [ ] The Proof block of the monkey-tasks PR that removes its fixed web
      waits comes from `verify proof`, with base and head verdicts.

## Outcome

(filled in before moving to done/)
