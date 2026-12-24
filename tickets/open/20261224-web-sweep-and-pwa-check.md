---
title: Web sweep, contact sheet and PWA check
created: 2026-12-24
priority: normal
assignee:
pr:
depends: [20261224-proof-blocks]
---

## Spec

Design unit 5.2. Build `verify web sweep`: every route at every
viewport, each waiting for its `ready` handle and
`document.fonts.ready`. It fails on a non-2xx response, a console error,
an empty page or sideways scroll, and writes a contact sheet. Build
`verify web pwa` from monkey-portfolio's PWA check.

## Acceptance

- [ ] A fixture page with a 2000 px wide element fails the sweep.
- [ ] Without that element, the sweep passes and writes a sheet.

## Outcome

(filled in before moving to done/)
