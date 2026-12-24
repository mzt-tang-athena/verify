# Notes for agents working in this repo

Read `README.md`, then `docs/README.md`. Then read
`docs/reference/agent-rules.md`. It holds the workspace layout and the
rules for any change that every home repo shares. project-template owns
that file, so edit it only there.

The ADRs in `docs/adr/` are the decision record. The tickets in
`tickets/` are the work queue.

## Rules for this repo

- The repo is public. Keep private host names, home paths, tokens,
  device serials and personal data out of every file, fixture and
  recorded dump.
- verify imports no app code. Code that names an app, a screen, a
  schema or a package id stays in that app. An app reaches verify only
  through its `verify.config.ts` adapter and the commands it names.
- Build to [the design](docs/reference/design.md). A change to a data
  shape, the exit codes or the handle grammar updates the design in the
  same PR. A change that reverses a decision gets a dated amendment in
  the ADR.
- A proof that needs KVM, an emulator or the daily timer runs on the
  Linux home server. Say so in the PR when you cannot run it.
