---
title: Publish 0.1.0
created: 2026-12-24
priority: high
assignee:
pr:
depends: [20261224-model-and-adapter-loader]
---

## Spec

Design unit 0.5. Add `publish.yml` and a release guide under
`docs/guides/`, as contracts publishes its packages. A tag `v<version>`
runs the gate, publint and a tag check, then `npm publish` with the
run's `GITHUB_TOKEN`. Then publish `0.1.0`.

`@playwright/test` is a peer range, `^1.66.1`. verify's own dev pin is
exact and follows the template's `.playwright-version`.

## Acceptance

- [ ] `npm view @mzt-tang-athena/verify@0.1.0` from a clean folder shows
      the package.
- [ ] A tag that differs from the package version fails the job before
      it publishes.
- [ ] publint passes in the gate.
- [ ] The release guide is linked from `docs/README.md`.

## Outcome

(filled in before moving to done/)
