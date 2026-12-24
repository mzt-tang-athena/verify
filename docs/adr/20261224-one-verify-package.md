# One verify package for every home app

- **Status:** accepted
- **Date:** 2026-12-24

## Context

Three home apps built their own verification kits. The most proven one
holds about 2,100 lines of scripts that name no part of its app. It
runs only from that repo. One app has no clock pin, so a test failed
when the local date moved past a month's 22nd day. One app checks its
screens on live data. Our browser agent also drives Playwright, but for
model-driven browsing.

## Decision

We create a public repo, `mzt-tang-athena/verify`. It publishes one
package, `@mzt-tang-athena/verify`, with `web` and `android` entry points
and a `verify` CLI. Journeys are Playwright Test files on both surfaces,
and each test is one claim. Each app keeps a `verify.config.ts` adapter
that names its commands, clock pin, seeds, ops and probes. verify runs
them as processes and imports no other app code. Apps pin an exact
version from GitHub Packages.

Every app installs the package in CI with the run's `GITHUB_TOKEN` and
`permissions: packages: read`. Private apps already install packages
this way. We use no personal access token and no org secret. Org
secrets do not reach private repos on the Free plan.

The package needs Node 26. Every app and both hosts move to Node 26
before verify's first release.

The daily run alerts through ntfy, the channel the home server already
uses.

The heavy-job lock moves into project-template, because every gate needs
it before packages install. The operator accepted this on 2026-12-24.

One part remains a proposal:

- **Proposed:** each app keeps its journeys beside its adapter, not in
  its verify skill folder.

## Alternatives

- **A package per surface.** Three release trains and three pins per
  app, to save two apps a few hundred kilobytes.
- **A Playwright core shared with the browser agent.** The overlap is
  about 150 lines, and that agent settles pages with fixed waits that
  verify bans. browser-driver stays a separate repo.
- **Copy the files into each app with template sync.** No pins, so one
  app cannot stay on a known version while another moves.
- **A JSON flow format.** It needs an interpreter, schema versions and
  flow migrations. Code journeys get type checks for free.
- **A private repo.** CI would draw on the org's shared free minutes,
  and CodeQL would cost money. The repo holds no personal data.
- **A read-only package token per private app.** It adds a secret to
  rotate in each repo, and the run's own token already reads packages.

## Consequences

Every app proves changes with the same commands and writes the same
`run.json`. One proof writer and one daily run then serve every app.
Servers, seeds and browsers share one pinned clock. Runs never start
on live data.

A verify release that changes a journey API breaks the apps' type check
until each bumps its pin. Android proofs need a Linux host with KVM, and
the emulator's clock is not pinned. We revisit the package split when
an app needs only part of it. We revisit the browser agent split when
a third shared piece appears.

The full design is in [the design reference](../reference/design.md).
