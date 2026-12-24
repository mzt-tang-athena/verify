---
title: Create the verify repo
created: 2026-12-24
priority: high
assignee: work-laptop
pr: 1
depends: []
---

## Spec

Design unit 0.3, first part. Create `mzt-tang-athena/verify` as a public
repo and onboard it to project-template, so the build can start from
tickets.

- Apply the org's settings for a public repo: squash merges only,
  delete the branch on merge, update branch, Dependabot alerts and
  security fixes, secret scanning with push protection, private
  vulnerability reporting, CodeQL default setup, and the "main stays
  put" ruleset.
- Take the shared files with the first template sync, and the rest of
  the template's files as "Use this template" would give them.
- Follow the docs convention: a short README, the docs index, a roadmap
  of themes, the design as a reference page, and the design's ADR.
- Queue the design's tickets for this repo in `tickets/open/`.

The media guard and the macOS CI job follow in
`20261224-media-guard-and-macos-ci`.

## Acceptance

- [x] The repo is public, with every setting above read back.
- [x] `scripts/check-doc-layout.sh` prints `docs: ok`.
- [x] `make lint-docs` passes.
- [x] `scripts/check-tickets.sh --strict` passes.
- [x] `scripts/gate.sh full` passes.
- [ ] CI is green on the PR's first run.

## Outcome

The repo is public with the org's settings and the "main stays put"
ruleset. A README-only seed went to main, and PR 1 brought the rest.
The first sync took 26 shared files from project-template, and the
template's other files came over as "Use this template" gives them.
The design is `docs/reference/design.md`, and its ADR is
`20261224-one-verify-package`. The 12 tickets for this repo sit in
`tickets/open/`. The CI result is in PR 1's Proof.

CodeQL default setup is on with no languages yet, because main holds
only the README. It picks up the languages when code reaches main.
