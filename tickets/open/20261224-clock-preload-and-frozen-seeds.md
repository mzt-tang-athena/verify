---
title: Clock preload, frozen seeds and the epoch
created: 2026-12-24
priority: normal
assignee:
pr:
depends: [20261224-web-launch-doctor-run-cleanup]
---

## Spec

Design unit 4.1, from "Where the clock pin lives" in
`docs/reference/design.md`. Ship `@mzt-tang-athena/verify/clock`, a Node
preload. With `VERIFY_CLOCK` and `VERIFY_EPOCH` set, `Date`,
`Date.now()` and argument-free `Intl.DateTimeFormat().format()` follow
the pin plus the time since the epoch, and `TZ` comes from the pin. In
frozen mode, for seeds, `new Date()` returns the pin.

Add `fixtures/server-app`, a Node server that renders `new Date()` and
`Intl` output server side. Test `Temporal.Now` on Node 26 and record
what it covers.

## Acceptance

- [ ] `fixtures/server-app` renders the pinned date and `Intl` output.
- [ ] Server and browser times differ by under one second.
- [ ] A seed run twice in frozen mode writes the same stamps.
- [ ] A fixture test records what `Temporal.Now` returns under the
      preload.

## Outcome

(filled in before moving to done/)
