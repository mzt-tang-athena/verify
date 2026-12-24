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

- [ ] The repo is public, with every setting above read back.
- [ ] `scripts/check-doc-layout.sh` prints `docs: ok`.
- [ ] `make lint-docs` passes.
- [ ] `scripts/check-tickets.sh --strict` passes.
- [ ] `scripts/gate.sh full` passes.
- [ ] CI is green on the PR's first run.

## Outcome

(filled in before moving to done/)
