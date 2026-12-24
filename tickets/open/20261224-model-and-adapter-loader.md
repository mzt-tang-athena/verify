---
title: The data model, adapter loader, protect check and reporter
created: 2026-12-24
priority: high
assignee:
pr:
depends: [20261224-media-guard-and-macos-ci]
---

## Spec

Design unit 0.4. Create the `packages/verify` workspace with Node 26
engines, and build the shapes in `docs/reference/design.md`, section
"Data shapes", as zod schemas with inferred types in `src/model/`:
`ClockPin`, `Handle`, `Step`, `Command`, `Seed`, `Op`, `Probe`, the
adapter, `Evidence` and `RunResult`.

- `defineAdapter` parses an adapter and names the bad field on failure.
- The protect check resolves every env value, in `state` and in each
  `Command.env`, and exits 2 when one points into `protect`.
- `outcomeOf(run)` and `exitOf(run)` derive the verdict from the facts.
  Nothing stores a verdict.
- A Playwright reporter writes `run.json` and `steps.jsonl` into the run
  folder.
- `dependency-cruiser` keeps `src/web` and `src/android` apart, and keeps
  both off app code.

## Acceptance

- [ ] A unit test feeds a bad adapter and the error names the field.
- [ ] A `state` path that resolves into `protect` exits 2.
- [ ] `outcomeOf` and `exitOf` tests cover every row of the exit table.

## Outcome

(filled in before moving to done/)
