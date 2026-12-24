---
title: Android lifecycle and step CLI
created: 2026-12-24
priority: normal
assignee:
pr:
depends: [20261224-android-readers-with-golden-dumps]
---

## Spec

Design unit 3.2. Build `verify android launch`, `doctor`, `<step>` and
`cleanup`, with the idle watch, port rules, the emulator lock, the
folder grant and `--avd`. Heavy commands (APK build, emulator) run
under the app checkout's `scripts/heavy.sh`. The emulator lock is
verify's own, Linux only, and taken after the heavy lock.

Blocked until these land outside this repo: the heavy lock in
project-template, and monkey-tasks on that lock. The lock move is a
proposal. If the operator rejects it, heavy commands run under the lock
the app's own gate takes.

## Acceptance

- [ ] On the Linux home server, a test adapter in verify's `test/`
      launches monkey-tasks' release APK and runs `tap`, `wait`, `shot`
      and `frames`.
- [ ] `verify android doctor` exits 0 after that launch.
- [ ] Cleanup stops only what verify started.

## Outcome

(filled in before moving to done/)
