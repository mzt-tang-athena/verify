# Roadmap

The themes verify works toward, from the migration in
[the design](reference/design.md#migration-in-verifiable-units). The order
of work lives in each ticket's `depends`. Shipped work lives in
`tickets/done/`. Some themes need work in the app repos and in
project-template. Those tickets live in the repo they change.

## Node 26 and a first release

Every app and both hosts run Node 26 first. Then verify gets its media
guard, its data model and its first release on GitHub Packages:

- `20261224-media-guard-and-macos-ci`
- `20261224-model-and-adapter-loader`
- `20261224-publish-the-first-release`

## The web lane

verify takes over monkey-tasks' web launch, doctor and cleanup. Its web
journeys lose their fixed waits, and `verify proof` writes the PR Proof
blocks.

## One heavy lock per host

The heavy-job lock moves from monkey-tasks into project-template, with a
macOS path. Every repo's gate then takes the same lock. This theme is a
proposal.

## The Android lane

verify reads Android screens with strict handles and drives the
emulator. monkey-tasks' Android journeys move onto it and then into
TypeScript, with no sleeps.

## A pinned clock for every app

Seeds, servers and browsers share one pinned clock. monkey-budget's
date tests pass on any real date.

## Synthetic data for every screen check

monkey-portfolio checks its screens on a synthetic seed instead of live
data, through `verify web sweep`.

## Soak and the daily run

`verify soak` proves a flake fix under load. A daily run on the home
server checks every enrolled app at `origin/main` and alerts through
ntfy.
