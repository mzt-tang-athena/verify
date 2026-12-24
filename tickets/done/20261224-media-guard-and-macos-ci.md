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

- [x] A test script plants a PNG outside the fixture folders and the
      check fails with its path; the same PNG under `fixtures/` passes.
- [x] `make ci` runs the check, and CI runs it on Linux.
- [x] PR CI is green on Linux. The macOS job runs weekly and on
      `workflow_dispatch`, not on pull requests.

## Outcome

`scripts/check-media.sh` reads the tracked files from `git ls-files`
and fails on any of the eleven extensions, in any letter case, outside
a root `fixtures/` or `packages/verify/test/fixtures/`. It names each
path. `scripts/test-check-media.sh` plants every extension in throwaway
repos and runs on bash 3.2 and bash 5. `make ci` and the `checks` job
run both.

The `checks-macos` job lives in `.github/workflows/macos.yml`, on a
weekly schedule and `workflow_dispatch`. GitHub gave it no runner on two
PR runs, which would block every merge, so it is off `pull_request`. The
laptop's macOS gate receipt covers laptop-built PRs and the weekly run
covers drift. The job fails red and has no alert wiring. It runs the media
test on the stock shell, then
puts Homebrew bash, coreutils and gnu-sed first and runs the script
checks and every script test. The template scripts need bash 4 and GNU
`date` and `stat`, so a stock macOS shell cannot run them yet. A ticket
in project-template should make them portable.
