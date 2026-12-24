---
title: Android journey fixture
created: 2026-12-24
priority: normal
assignee:
pr:
depends: [20261224-android-lifecycle-and-step-cli]
---

## Spec

Design unit 3.4. Add a Playwright fixture that drives adb, so Android
journeys are `*.journey.ts` files like web ones. verify's config
builder forces `retries: 0`, `workers: 1` and `fullyParallel: false` on
Android, and sets the test timeout above the cold launch. Launch runs
once per worker in a worker-scoped fixture.

## Acceptance

- [ ] A fixture journey taps, waits and shoots on the Linux home server.
- [ ] A config asking for 2 workers on Android is refused.

## Outcome

(filled in before moving to done/)
