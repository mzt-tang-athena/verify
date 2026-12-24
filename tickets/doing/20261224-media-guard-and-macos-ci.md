---
title: Media guard and macOS CI
created: 2026-12-24
priority: high
assignee: work-laptop
pr: 2
depends: [20261224-create-the-verify-repo]
---

## Spec

The rest of design unit 0.3, after the repo and its template setup
landed in `20261224-create-the-verify-repo`. The design is
`docs/reference/design.md`, section "CI cost and repo visibility".

The repo is public, so CI must refuse personal data by structure:

- Add a check that fails when any tracked image, video or database
  file sits outside `fixtures/` and `packages/verify/test/fixtures/`.
  Match by extension: `png`, `jpg`, `jpeg`, `gif`, `webp`, `mp4`,
  `webm`, `mov`, `db`, `sqlite`, `sqlite3`. `make ci` and the checks
  job run it.
- Add a macOS job to CI next to the Linux one, so the macOS path of
  every script stays tested. The approved design asks for it, and
  macOS minutes cost nothing on a public repo.

The scrubber test for recorded dumps lands with the dumps, in
`20261224-android-readers-with-golden-dumps`.

## Acceptance

- [ ] A test script plants a PNG outside the fixture folders and the
      check fails with its path; the same PNG under `fixtures/` passes.
- [ ] `make ci` runs the check, and CI runs it on Linux and macOS.
- [ ] CI is green on both runners.

## Outcome

(filled in before moving to done/)
