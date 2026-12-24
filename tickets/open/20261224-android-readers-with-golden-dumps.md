---
title: Android readers with golden dumps
created: 2026-12-24
priority: normal
assignee:
pr:
depends: [20261224-web-launch-doctor-run-cleanup]
---

## Spec

Design unit 3.1. Port the ui reader, the handle grammar, and the PNG,
frames, colour and shade readers from monkey-tasks into `src/android/`.
Record uiautomator dumps and dumpsys output from monkey-tasks, scrub
them, and keep them under `packages/verify/test/fixtures/`.

A handle must match exactly one node. Today's reader takes the first
match; verify fails the step with the count.

Add the scrubber test from the design: it fails on a device serial, an
IMEI-like number or a home path in any recorded dump.

## Acceptance

- [ ] Golden tests in CI: each recorded dump gives the same answer as
      monkey-tasks' `android-ui.mjs`, except an ambiguous handle, which
      fails with the count.
- [ ] The scrubber test fails on a planted serial, IMEI-like number and
      home path, and passes on the committed dumps.

## Outcome

(filled in before moving to done/)
