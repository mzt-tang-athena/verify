# verify

One verification tool for the home apps. Agents prove a change with the
same commands in every app. Each proof runs from a seeded, clock-pinned
start to evidence in the pull request. The repo will publish one package,
`@mzt-tang-athena/verify`, with `web` and `android` entry points and a
`verify` CLI. Each app keeps a small adapter, `verify.config.ts`, and its
own journeys.

## Status

New. The design stands, and no package code exists yet. The build
starts with the tickets in `tickets/open/`, in the order their `depends`
set.

## Quick start

Set up a checkout:

1. Clone the repo to `~/code/verify/main`.
2. Run `make hooks` once.
3. Set up the package token and run `npm ci`. The
   [toolchain guide](docs/guides/toolchain.md) has the steps.

[The design](docs/reference/design.md) shows what an app will write. An
app writes an adapter with its commands, clock pin, seeds and routes. Its
journeys are Playwright tests, and each test is one claim.

## Develop

- `make lint` runs the fast checks and the prose lint.
- `make ci` runs the same steps as the CI workflow.
- `scripts/gate.sh full` runs `make ci` and writes a receipt for the head.

Work starts as a ticket in `tickets/`. Agents read `AGENTS.md` first.
The [toolchain guide](docs/guides/toolchain.md) covers Node, the gate,
template sync and the hooks.

## Docs

Start at [the docs index](docs/README.md). It links the design, the
roadmap, every guide and reference page, and the decision record.
