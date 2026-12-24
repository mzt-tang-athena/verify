---
title: Web launch, doctor, run and cleanup
created: 2026-12-24
priority: normal
assignee:
pr:
depends: [20261224-publish-the-first-release]
---

## Spec

Design unit 1.1. Build `verify web launch`, `verify web doctor`,
`verify web run` and `verify web cleanup`, generalized from monkey-tasks'
web lane. Add `fixtures/static-app`, a page with labels and testIDs and
no framework, to test them in CI.

- Launch runs the adapter's seed, then `build` and `start`, and waits on
  `ready`. It records the fingerprint of the adapter folder.
- Doctor warns when the fingerprint changed after launch.
- Ports follow the adapter's `basePort` and `.worktree.env`. A busy port
  that verify did not start is refused.
- Cleanup stops only the pids verify started, never by name.

Blocked until monkey-tasks runs Node 26 in CI.

## Acceptance

- [ ] On `fixtures/static-app` in CI, a run writes a `run.json` that
      parses.
- [ ] An edit after launch makes doctor warn that the build is stale.
- [ ] A busy port that is not ours is refused.
- [ ] Cleanup leaves a foreign process on the port alive.

## Outcome

(filled in before moving to done/)
