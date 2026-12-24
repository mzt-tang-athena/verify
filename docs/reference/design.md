# Design

The design for verify, accepted on 2026-12-24. The decision and its
alternatives are in the ADR
[20261224-one-verify-package](../adr/20261224-one-verify-package.md). The
build order is in [the roadmap](../roadmap.md) and the tickets.

## Summary

- **Goal:** agents prove a change in any home app with the same commands
  everywhere. Each proof runs from a seeded, clock-pinned start to
  evidence in the PR.
- **Shape:** this repo publishes one package, `@mzt-tang-athena/verify`,
  with `web` and `android` entry points and one `verify` CLI.
- **Runner:** journeys are Playwright Test files on both surfaces. Each
  `test()` title is one claim. Android gets a Playwright fixture that
  drives adb.
- **Apps keep** a `verify.config.ts` adapter: commands, clock pin, seeds,
  ops, probes and routes. They also keep their journeys, feature maps,
  and anything that names a screen or schema.
- **The heavy lock moves to project-template** (proposed). Gates in every
  repo need it before `npm ci` runs.
- **browser-driver stays separate.** About 150 lines overlap, and the two
  tools want opposite page waits.
- **Cost:** none. The repo is public, and verify makes no model calls.
  The agent session is the planner.

## Context

| App | What it has | Strong points | Gaps |
| --- | --- | --- | --- |
| monkey-tasks | 36 scripts (3,338 lines), 5 web and 21 Android journeys (4,521 lines), a feature map | Web launch, doctor and evidence. Android lanes, frames, notification press, cold start. Proof standards. | Linux only. Every path names monkey-tasks. Two journeys use `waitForTimeout`, and many Android journeys `sleep`. |
| monkey-budget | A verify skill, 17 e2e specs, a SQLite seed | Deterministic seed rows, CI e2e | No clock pin: a test failed when the local date moved from day 22 to day 23. The seed stamps `new Date()`. CI retries once. |
| monkey-portfolio | A UI sweep, a PWA check and an interactions check | A route by width sweep for overflow and console errors | Runs on the live database. No seed. Fixed waits. CI retries once. |

About 2,100 of monkey-tasks' script lines name no part of the app, once
cold start stays behind. They are the proven core.

## Data shapes

The CLI, the fixtures, the proof writer and the daily run share these
shapes. They live in `src/model/` as zod schemas with inferred types.
Stored files hold only facts. Verdicts and exit codes are functions of the
facts, so the two can never disagree.

### Clock pin

```ts
interface ClockPin {
  local: string;   // wall time in the zone, no offset: "2026-10-26T09:00"
  zone: string;    // IANA: "Pacific/Auckland"
  locale: string;  // "en-NZ"
}
```

The offset comes from `zone`, so a pin cannot hold an offset that
disagrees with its zone.

At run start verify takes one host instant, the epoch, and passes
`VERIFY_CLOCK` and `VERIFY_EPOCH` to every process. Each process computes
now as the pin plus the time since the epoch. The seed, the server and
the browser then agree to the millisecond. Seeds run frozen at the pin,
with no time passing, so two seed runs write the same stamps.

### Handle

```ts
type Handle =
  | { kind: "node"; text: string; match: "exact" | "substring"; within: Handle | null }
  | { kind: "point"; x: number; y: number };
```

- Written as `add task`, `~TODAY`, `task-row:Call Mum>>mark done` or
  `@540,1200`. Steps store the parsed form.
- Resolution order on both surfaces: accessibility label, then testID,
  then visible text.
- **A handle must match exactly one node.** Two or more matches fail the step
  with the count, on both surfaces. Strict on both is the deterministic
  choice.

### Step

One record per driver call, from a journey or from the CLI, appended to
`steps.jsonl`.

```ts
type Act =
  | { kind: "tap"; handle: Handle; timeoutS: number }
  | { kind: "wait" | "gone"; handle: Handle; timeoutS: number }
  | { kind: "scroll-to"; handle: Handle; direction: "up" | "down" }
  | { kind: "type"; text: string; secret: boolean }
  | { kind: "key"; key: string }
  | { kind: "swipe" | "drag" | "hold-drag"; handle: Handle; dx: number; dy: number; ms: number }
  | { kind: "goto"; path: string }
  | { kind: "keyboard"; state: "up" | "down"; timeoutS: number }
  | { kind: "animations"; state: "on" | "off" }
  | { kind: "restart" };

type StepAction =
  | Act
  | { kind: "read"; what: "has" | "bounds" | "text" | "list"; handle: Handle | null }
  | { kind: "shot"; name: string; boxes: Handle[] }
  | { kind: "frames" | "record"; name: string; seconds: number; during: Act }
  | { kind: "dump" | "log"; name: string }
  | { kind: "op"; op: string; args: Record<string, string> }
  | { kind: "probe"; probe: string; args: Record<string, string>; as: string };

type Step = {
  seq: number;
  action: StepAction;
  screen: string | null;   // contact-sheet row
  atMs: number;            // since the epoch
  ms: number;
  attempts: number;        // internal tries: ui dumps, the type read-back
  evidence: EvidenceId[];
} & ({ outcome: "ok" } | { outcome: "failed"; error: string });
```

- verify has no sleep action. `frames` and `record` wrap one `Act`, so they
  cannot nest.
- `attempts` above 1 is not hidden. The proof lists each such step, and
  `verify soak` counts them.
- A `type` step with `secret: true`, or into a field whose label names a
  password, token or secret, stores `"••••"`.

### Seed, op and probe

All three are commands the app declares. verify runs them as child
processes and never imports app code.

```ts
interface Command { argv: string[]; cwd?: string; env?: Record<string, string>; timeoutS: number }

interface Seed {
  describe: string;
  web: Command | null;                                 // writes into the state folder
  android: { run: Command; push: string } | null;      // writes a folder, verify pushes it
  dump: Command;                                       // prints a canonical text dump of the state
}

interface Op {
  describe: string;
  bypass: string;          // the UI path it skips; the proof lists it
  surfaces: ("web" | "android")[];
  args: z.ZodObject;       // parsed before the command runs
  run: Command;            // prints JSON test values on stdout
}

interface Probe {
  describe: string;
  args: z.ZodObject;
  run: Command;            // reads only; prints {"value": string}
}
```

- verify passes `VERIFY_CLOCK`, `VERIFY_EPOCH`, `VERIFY_STATE`,
  `VERIFY_RUN` and, on Android, `ANDROID_SERIAL`.
- Seed idempotency compares two `dump` outputs, not file bytes. SQLite
  page layout and WAL files are not part of the contract.
- monkey-tasks' Android `note` step becomes a probe that runs
  `adb exec-out cat` on a vault path.

### Adapter

`verify.config.ts`, beside the `package.json` that installs verify. It may
import the app's own test data, such as monkey-tasks' `TODAY`.

```ts
export default defineAdapter({
  app: "monkey-budget",
  clock: { local: "2026-12-23T09:00", zone: "Pacific/Auckland", locale: "en-NZ" },
  state: { SQLITE_PATH: "{state}/app.db" },
  protect: ["data/app.db"],
  seeds: { default: { describe: "two months of budget", web: { argv: ["npx", "tsx", "e2e/setup.ts"], timeoutS: 60 }, android: null, dump: { argv: ["npx", "tsx", "verify/dump.ts"], timeoutS: 30 } } },
  ops: {},
  probes: { row: { describe: "one SQL row as JSON", args: z.object({ sql: z.string() }), run: { argv: ["npx", "tsx", "verify/probe-row.ts"], timeoutS: 10 } } },
  web: {
    build: { argv: ["npm", "run", "build"], timeoutS: 600 },
    start: { argv: ["npm", "run", "start"], env: { PORT: "{port}", API_TOKEN: "" }, timeoutS: 120 },
    ready: { path: "/", status: 200, handle: "Budget" },
    fingerprintIgnore: ["data/", ".next/", "build/"],
    basePort: 3300,
    viewports: { phone: [390, 844], desktop: [1440, 900], narrow: [320, 720] },
    cookies: [],
    routes: [{ path: "/", ready: "Budget" }, { path: "/insights", ready: "Insights" }],
    allowHosts: [],
  },
  android: null,
  journeys: "verify/journeys",
});
```

- `state` is the only place paths live. verify checks every resolved env
  value, in `state` and in each `Command.env`, against `protect`, and
  exits 2 on a hit.
- verify always runs the seed before it starts a server. No flag skips
  it, so a run never starts on live data.
- The fingerprint covers every tracked and untracked file under the
  adapter's folder, minus `fingerprintIgnore`. Lock files and configs are
  in by default.
- `ready.handle` replaces monkey-tasks' render probe. The `__vault` hook
  check moves into the app's `vault.ts` helper, which throws a named error
  when the build lacks the hooks.
- `journeys` points beside the adapter. We propose that home. The other
  choice keeps them in the app's verify skill folder.

monkey-tasks adds:

```ts
android: {
  package: "dev.monkey.monkeytasks",
  apk: { argv: ["bash", "scripts/android-apk.sh", "."], timeoutS: 3600 },
  device: { image: "system-images;android-35;google_apis;x86_64", profile: "pixel_7", size: [1080, 2400] },
  avd: null,                       // a fixed name for the release smoke, else one AVD per port
  folderGrant: { when: "connect vault folder", path: ["Documents", "obsidian-vault"] },
  permissions: ["android.permission.POST_NOTIFICATIONS"],
  ready: "~task-row:",
  basePort: 5580,
}
```

### Journeys, claims and variants

- A journey is a Playwright Test file, `*.journey.ts`, in the app.
- **Each `test()` is one claim, and its title is the claim's text.** A
  claim holds only when every `expect` in it passed, so a claim cannot
  show as held without a check.
- `unproven(claim, reason)` adds a Playwright annotation for what this
  surface cannot prove. The proof lists it as not verified.
- **Variants are Playwright projects in the app's config.** verify's
  config extends the app's. The app's motion setup then stays the one
  place that marks a journey to run once.
- Each project names its mechanism. Web `reduced-motion` emulates the
  media query. Android `animations-off` sets the three scales to 0.
- verify's config builder forces `retries: 0`. For Android it also forces
  `workers: 1` and `fullyParallel: false`, and sets the test timeout above
  the cold launch. Launch runs once per worker in a worker-scoped fixture.
- verify's `page` fixture makes `waitForTimeout` throw. An ESLint rule
  shipped in verify bans it in `*.journey.ts` too.

### Evidence

```ts
interface Evidence {
  id: EvidenceId;
  step: number | null;
  kind: "shot" | "boxed-shot" | "frames" | "sheet" | "video" | "trace" | "dump" | "probe" | "log" | "report";
  path: string;          // relative to the run folder
  sha256: string;
  bytes: number;
  caption: string;
}
```

### Run result

`run.json`. The proof writer and the daily run read only this file and
the evidence it lists.

```ts
interface RunResult {
  schema: 1;
  run: RunId;
  app: AppId;
  tool: { version: string };
  commit: { head: string; dirty: boolean; fingerprint: string };
  surface: "web" | "android";
  host: { label: string; os: "linux" | "darwin"; cpus: number; load1: number };  // label from VERIFY_HOST_LABEL, never a hostname
  clock: ClockPin & { epoch: number };
  device: { dateAtStart: string; dateAtEnd: string } | null;
  seed: string;
  tests: TestResult[];
  aborted: { kind: "broken" | "unavailable"; reason: string } | null;
}

interface TestResult {
  file: string;
  claim: string;               // the test title
  project: string;             // the variant
  outcome: "passed" | "failed" | "broken";   // broken: a verify or driver error, not an expect
  stepsWithRetries: number;
  unproven: { claim: string; reason: string }[];
  ms: number;
  evidence: EvidenceId[];
}
```

`outcomeOf(run)` and `exitOf(run)` derive the verdict:

| Exit | Outcome | When |
| --- | --- | --- |
| 0 | pass | Every test passed |
| 1 | fail | A test failed: a product signal |
| 2 | broken | A test broke, the adapter is wrong, or the device date changed mid-run |
| 75 | unavailable | The lock timed out or the host has no spare CPU |

verify has no flaky verdict. `verify soak` runs a journey N times and exits
1 on any failure, with the counts.

### Run folder

```text
<adapter folder>/build/verify/runs/<run id>/
  run.json        RunResult
  steps.jsonl     Step, one per line
  evidence/       shots, frames, sheets, dumps, probes, logs
  report/         Playwright HTML report and traces
```

Lane ports stay as they are in monkey-tasks: `.worktree.env` sets
`VERIFY_PORT` and `ANDROID_VERIFY_PORT` per worktree. Host locks live in
`$XDG_STATE_HOME/verify/`.

## Layout

We weighed three layouts:

| | A. Core plus a package per surface | B. One package, two entry points | C. B plus a Playwright core shared with browser-driver |
| --- | --- | --- | --- |
| Packages | `verify-core`, `verify-web`, `verify-android` | `verify` with `./web`, `./android` exports | `verify` and a `playwright-kit` that browser-driver also uses |
| Versions | 3 trains, or lockstep with 3 publish jobs | 1 version, 1 tag | 2 trains, 2 consumer sets |
| Boundary | Package edges | `exports` map plus `dependency-cruiser` | Package edges for the shared part |

| Criterion | A | B | C |
| --- | --- | --- | --- |
| Maintenance for one person | Medium. 3 manifests, 3 publint runs, version skew inside each app. | **Low.** One release, one pin per app. | High. A wait change must suit a model loop and a replay. |
| Determinism | Same as B | Same as A | **Worse.** browser-driver settles with a fixed 250 ms wait, and its `wait` sleeps 2 s. |
| Migration effort | B plus 3 scaffolds | Baseline | B plus a browser-driver refactor |
| What it buys | Two apps skip the Android code | Simplicity | 150 lines of aria snapshot parsing written once |

browser-driver targets elements by `aria-ref`, a ref that lives for one
snapshot. verify targets labels and testIDs that hold across runs. The
real overlap is `parseSnapshot` and `outline`, about 150 lines, which
verify needs only for a web `list` command we leave out. We revisit
when a third overlap appears.

We chose layout B.

```mermaid
flowchart LR
  subgraph tpl["project-template (synced files)"]
    heavy["scripts/heavy.sh<br/>one heavy job per host"]
  end
  subgraph verify["mzt-tang-athena/verify (public)"]
    pkg["@mzt-tang-athena/verify<br/>core · web · android · CLI"]
  end
  subgraph app["each app repo"]
    cfg["verify.config.ts"]
    j["journeys/*.journey.ts"]
    sk["SKILL.md + feature map"]
  end
  pkg -- "exact pin" --> app
  tpl -- "make sync-template" --> app
  cfg -- "commands as processes" --> pkg
  pkg -- "heavy jobs wrap with" --> heavy
  pkg --> run["run.json + evidence"]
  run --> proof["verify proof → PR Proof blocks"]
  run --> daily["verify daily on the home server"]
```

### Why B

- **One owner per decision.** One version holds the clock, the handle
  grammar and the result shape.
- **Least to maintain.** One release, one pin, one changelog. The import
  lint gives the only benefit A's package edges add.
- **Playwright Test runs both surfaces.** Projects give variants,
  `test.step` gives the step log, and attachments give evidence. verify
  writes a reporter and fixtures, not a runner.
- **No model in the loop.** The agent drives through `verify android
  <step>` or a journey file. Every journey is a saved flow that replays
  with no model call.

### Repo layout

```text
verify/
  packages/verify/
    src/model/      the schemas above
    src/core/       adapter loader, protect check, run folder, reporter, clock, ports, proof, sheet, soak
    src/web/        fixtures, launch, doctor, sweep, pwa, the clock preload
    src/android/    emulator lifecycle, emulator lock, adb driver, ui reader, frames, colour, shade
    src/cli.ts
    test/fixtures/  scrubbed uiautomator dumps, dumpsys output, golden PNGs
  fixtures/
    static-app/     labels and testIDs, no framework
    server-app/     a Node server that renders new Date() and Intl output server side
  docs/
```

## How apps consume it

- Publish like contracts: a tag `v<version>` runs `publish.yml`. It runs
  the gate, publint and the tag check, then `npm publish` with
  `GITHUB_TOKEN`.
- Apps pin exactly:
  `npm install -D --save-exact @mzt-tang-athena/verify@<version>`.
- **Package auth in app CI.** Every app, public or private, installs with
  the run's `GITHUB_TOKEN` and `permissions: packages: read`. Two private
  apps already install packages this way. They need no personal access
  token and no org secret. Org secrets do not reach private repos on the
  Free plan.
- `@playwright/test` is a peer range, `^1.66.1`. This departs from the
  template's exact-pin ADR on purpose. A peer installs nothing, and the app's
  exact pin picks the browser build. A Playwright bump then needs no
  verify release. verify's own dev pin is exact and synced by the
  template.
- Engines: Node 26, as contracts needs. Every consumer and both hosts move
  first.

## Where the heavy lock lives

Proposed: the lock moves from monkey-tasks to **project-template**, as
synced `scripts/heavy.sh` and `scripts/lock-holder.sh`.

- Every repo's gate takes it through `scripts/gate-prelude.sh` before
  `npm ci`, so it cannot live in an npm package.
- The lock file is host-wide, from `HEAVY_LOCK_FILE`. During the migration
  it defaults to `/tmp/monkey-tasks-heavy.lock` on Linux, so old worktrees
  and the release script share it. One later unit renames it.
- Linux keeps today's behaviour: a capped `systemd-run` unit, `flock -o`,
  `--keep-child`, `--background`, the env file, and ancestor holders run
  in place.
- macOS has no `systemd-run`, `lslocks` or `/proc`. There the script takes
  the lock with `flock -o` (Homebrew's `flock`) and marks holders with
  `HEAVY_LOCK_HELD=1`, which a nested call honours. No memory cap.
- verify wraps its heavy commands (build, APK, emulator) with
  `scripts/heavy.sh` from the app checkout. The emulator lock is verify's
  own and Linux only, taken after the heavy lock, never before.
- `/tmp/monkey-tasks-e2e.lock` guards monkey-tasks' e2e default port. It
  stays in that app.

## Where the clock pin lives

The app owns the value. verify owns the mechanism.

| Layer | Mechanism | Pinned? |
| --- | --- | --- |
| Seed | The preload in frozen mode: `new Date()` returns the pin | Yes |
| Node server | `node --import @mzt-tang-athena/verify/clock`: `Date`, `Date.now()` and argument-free `Intl.DateTimeFormat().format()` follow pin plus elapsed since the epoch; `TZ` from the pin | Yes. Not SQLite's `date('now')`, which is native. Apps pass dates from JS. |
| Browser | `page.clock.install` at pin plus elapsed; `timezoneId` and `locale` from the pin | Yes |
| Android | Seed dates shift to the device's today; zone from the pin | **No.** The device keeps real time. verify records the device date at start and end, and a run that crosses local midnight ends `broken`. Journeys read today from `run.json`, never the host's `date`. |

The preload is a standalone export, so an app's own e2e suite can use it
in its `webServer.command`. Nobody has checked `Temporal.Now` under the
preload on Node 26 yet, so it gets a fixture test.

## How evidence lands in PR Proof blocks

`verify proof <run> [--before <run>] --out <dir>` writes `proof.md` and
copies the media it names.

- One collapsed `<details>` block per journey file and project. The
  summary holds the verdict, such as
  `capture · reduced-motion: fixed (failed on base)`.
- Inside: the command, the host label, head and base commits, the clock
  pin and the seed. A claims table follows, with Base, Head and Verdict
  columns.
- Verdicts: fixed, now passes, still passes, regressed, still fails.
- Up to three boxed shots per block. Steps with retries and `unproven`
  claims list below the table.
- Paths are relative to the repo. Media paths start with `./`, so a PR
  tool can attach them. Long logs go to a PR comment that the block links.
- Seeds are synthetic by construction, so no evidence needs a data
  filter.

## CI cost and repo visibility

| | Public | Private |
| --- | --- | --- |
| Actions minutes | Free on standard runners, Linux and macOS | 2,000 a month shared with every private repo in the org. At a $0 limit, CI stops in each of them when spent. |
| CodeQL | Free | Paid Advanced Security |
| Package storage | Free | 500 MB, then billed |
| Exposure | The code is public | None |

verify holds no personal data. Adapters, seeds and journeys live in the
apps, and the apps that hold personal data stay private. The repo is
public.

Structural guards in verify's CI:

- Any image, video or database file outside `fixtures/` and
  `packages/verify/test/fixtures/` fails the build.
- A scrubber test fails on a device serial, an IMEI-like number or a home
  path in a recorded dump.
- The template's `check-secrets.sh` runs in the gate.

PR CI runs on Linux only. GitHub did not give the `macos-latest` job a
runner on two PR runs, and a required job that never starts blocks every
merge. The macOS path is covered two ways:

- A PR built on the laptop carries the laptop's macOS gate receipt.
- The `macos` workflow runs the same script checks and tests every week
  and on `workflow_dispatch`. It fails red and sends no alert, because the
  repo is public and the home server's ntfy is tailnet-only. The home
  server watches the scheduled run.

## Determinism rules the tool enforces

| Rule | Where |
| --- | --- |
| Retries 0 | verify's config builder; the apps' own configs move to 0 in their own units |
| No sleeps | No sleep action; `waitForTimeout` throws; ESLint rule |
| One clock and one epoch | `ClockPin` plus `VERIFY_EPOCH`; Android midnight crossing is `broken` |
| A fresh seeded state, never live data | Seed always runs into `state`; `protect` checked on every env value |
| Strict handles | One match or the step fails |
| No stray network | Browser contexts refuse hosts outside `allowHosts` |
| No stale build | Fingerprint of the whole adapter folder |
| One heavy job per host, one driver per emulator | Template heavy lock; verify's emulator lock; `workers: 1` on Android |
| Kill only what we started | pid ownership, never by name |
| Internal retries are visible | `attempts` on every step |

## What stays in each app

| App | Keeps | Moves to verify |
| --- | --- | --- |
| monkey-tasks | Adapter, journeys, feature map, `app/e2e` helpers, vault hooks, `serve.py`, APK build and JS swap, `android-seed.ts` (as the seed command), `sync-peer.mjs`, `android-handle.mjs`, cold start (`android-coldstart.sh`, `coldstart.mjs`, `coldstart.pbtxt`), the `cold-field` and `note` steps (as a helper and a probe), the release smoke (as a journey), `/tmp/monkey-tasks-e2e.lock` | Launch, doctor, drive, cleanup, evidence config, port rules, emulator lifecycle and lock, idle watch, adb driver, ui reader, frames, PNG and colour readers, shade and press |
| monkey-budget | Adapter, seed, dump, e2e suite, design checks | Nothing; it gains the clock preload, launch, doctor and proof |
| monkey-portfolio | Adapter, a new seed and dump, the interactions check as a journey | Its UI sweep becomes `verify web sweep`; its PWA check becomes `verify web pwa` |

Code that names an app, a screen, a schema or a package id stays in the
app.

## Migration in verifiable units

Each unit starts green, makes one change and ends in a check that would
fail on a regression. A unit may break things only inside its own PR. The
hosts are a macOS laptop and a Linux home server with KVM.

### Phase 0: Node 26 and the repo

| Unit | Change | Check |
| --- | --- | --- |
| 0.1 | Node 26 on both hosts. monkey-tasks, monkey-budget and monkey-portfolio CI on Node 26, one PR each. | Each repo's CI and `scripts/gate.sh full` green on Node 26. |
| 0.2 | monkey-budget and monkey-portfolio set `retries: 0` in their Playwright configs. | 20 repeats of each suite pass. A flake found here gets a root-cause ticket ahead of 0.3. |
| 0.3 | Create `verify` from project-template, public: gate, sync, CI on Linux, a weekly macOS run, CodeQL, the media and scrubber guards. The repo, CodeQL and Linux CI land first; the media guard and macOS CI follow; the scrubber lands with the recorded dumps in 3.1. | Gate green; a planted PNG outside fixtures fails CI. |
| 0.4 | The schemas, adapter loader, protect check and reporter. | Unit tests: a bad adapter names the field; a `state` path that resolves into `protect` exits 2; `outcomeOf` covers every row of the exit table. |
| 0.5 | `publish.yml` and the release guide; publish `0.1.0`. | `npm view` from a clean folder shows it; a tag that differs from the version fails the job. |

### Phase 1: monkey-tasks web lane

| Unit | Change | Check |
| --- | --- | --- |
| 1.1 | verify: `verify web launch`, `doctor`, `run`, `cleanup`. | On `fixtures/static-app` in CI: a run writes a valid `run.json`; an edit after launch makes doctor warn stale; verify refuses a busy port that is not ours; cleanup leaves a foreign process on the port alive. |
| 1.2 | monkey-tasks: adapter, pin, `ready.handle`, the `__vault` check in `vault.ts`; delete the old launch, doctor, drive, cleanup, probe and env scripts; update its verify skill. | **Parity, three ways:** (a) `npx playwright test --list` gives the same tests and projects on base and head; (b) the resolved config matches except the evidence paths; (c) the doctor negatives from 1.1 hold in the app. The 5 journeys pass. |
| 1.3 | monkey-tasks: replace the two `waitForTimeout(300)` in `task-editor.journey.ts` with the UI state they wait for; turn on the lint rule. | The journey passes 50 repeats under `scripts/gate.sh`'s load; the rule fails a planted `waitForTimeout`. |
| 1.4 | verify: `verify proof`. | The 1.3 PR's Proof block comes from `verify proof`, with base and head verdicts. |

### Phase 2: the heavy lock to the template

| Unit | Change | Check |
| --- | --- | --- |
| 2.1 | project-template: `scripts/heavy.sh` and `lock-holder.sh` from monkey-tasks, generalized by `HEAVY_LOCK_FILE`, with a macOS path; `test-heavy.sh` on the copy list. | `test-heavy.sh` passes on the Linux host. Its flock-only cases pass on macOS. Two jobs started together log non-overlapping start and end times on both. |
| 2.2 | monkey-tasks: sync the template; the prelude and wrappers use the synced script; delete the old copies; edit the Makefile targets that ran them. | `scripts/gate.sh full` and `test-release.sh` pass on the Linux host. A job under an old worktree's copy and one under the new script serialize, because they share `/tmp/monkey-tasks-heavy.lock`. |

### Phase 3: monkey-tasks Android lane

| Unit | Change | Check |
| --- | --- | --- |
| 3.1 | verify: ui reader, handle grammar, PNG, frames, colour and shade readers, with scrubbed recorded dumps. | Golden tests in CI: each recorded dump gives the same answer as today's `android-ui.mjs`, except an ambiguous handle, which now fails with the count. |
| 3.2 | verify: `verify android launch`, `doctor`, `<step>`, `cleanup`, idle watch, port rules, emulator lock, folder grant, `--avd`. | On the Linux host, a test adapter in verify's `test/` launches monkey-tasks' release APK, runs `tap`, `wait`, `shot` and `frames`, and doctor exits 0. |
| 3.3 | monkey-tasks: the `android` block; the 21 bash journeys and the release smoke call `verify android`; `note` becomes a probe; delete the moved scripts; Makefile edits. | On the Linux host: all 21 journeys and the smoke pass with the same evidence file names; the release script runs the smoke on the fixed AVD; a journey that hits an ambiguous handle gets a `>>` scope, listed in the PR. |
| 3.4 | verify: the Android Playwright fixture with `workers: 1` and the launch-length timeout. | A fixture journey taps, waits and shoots on the Linux host; verify refuses a config asking for 2 workers. |
| 3.5 | monkey-tasks: port the bash journeys to `*.journey.ts`, a few per PR. Each `sleep` becomes the UI state it waited for. | Each ported journey passes 20 repeats with its evidence names. The last PR deletes the bash runner path. |

### Phase 4: monkey-budget

| Unit | Change | Check |
| --- | --- | --- |
| 4.1 | verify: the clock preload, frozen seed mode and the epoch. | `fixtures/server-app` renders the pinned date and `Intl` output; server and browser times differ by under one second; the seed writes the same stamps twice. |
| 4.2 | monkey-budget: adapter, pin, seed `dump`, the preload in its `webServer.command`, a journeys folder with a daily-target journey. CI installs verify with `GITHUB_TOKEN`. | **Mutation:** the daily-target spec from before its date fix passes pinned to day 22 and fails pinned to day 23; the current spec passes at every date the fix listed. Two seeds give one dump. The CI install succeeds. |

### Phase 5: monkey-portfolio

| Unit | Change | Check |
| --- | --- | --- |
| 5.1 | monkey-portfolio: a synthetic seed and dump. | Two seeds give one dump. The live database is in `protect`. |
| 5.2 | verify: `verify web sweep` (routes by viewport, each waits for its `ready` handle and `document.fonts.ready`; non-2xx, console errors, empty page, sideways scroll; a contact sheet) and `verify web pwa`. | A fixture page with a 2000 px element fails the sweep; without it, it passes and writes a sheet. |
| 5.3 | monkey-portfolio: adapter with its display currency cookie, pin; delete its UI sweep and PWA scripts; the interactions check becomes a journey with web-first waits. CI installs verify with `GITHUB_TOKEN`. | The sweep passes at 320, 360 and 1280. The live database's digest is the same before and after, and the resolved `SQLITE_PATH` sits in the state folder. The interactions journey passes 20 repeats. |

### Phase 6: the extras

| Unit | Change | Check |
| --- | --- | --- |
| 6.1 | `verify soak <journey> --times N --load K`. | On the commit before a known flake fix, 50 runs at load 8 fail at least once; on the fix's head, 50 of 50 pass. |
| 6.2 | `verify daily` on the home server: a systemd user timer over each enrolled app at `origin/main`, a results ledger, ntfy alerts. | A planted failure alerts once and writes one ledger line. Exit 75 retries next hour; three 75s in a row, or no result by evening, alert as broken. |
| 6.3 | Rename the host lock file from the monkey-tasks name. | Gates in every repo take the new file; nothing uses the old file for a week of ledger lines. |

## What we leave out for now

- **A model loop.** browser-driver owns model-driven browsing, and verify
  spends nothing on models.
- **A shared Playwright package with browser-driver.** 150 lines of
  overlap, opposite waits.
- **A JSON flow language, flow healing, recording a CLI session into a
  journey.** Add recording when agents write the same journey by hand
  twice.
- **Interactive web stepping.** It needs a browser daemon.
- **Pixel diffs.** Fonts and emulator rendering differ by host. The
  contact sheet is for people to read by eye.
- **Request fakes as a feature.** `page.route` covers today's needs.
- **Video trimming.** No ffmpeg on the hosts. Frame grids for agents, mp4
  for people.
- **Pinning the emulator's clock.** It needs `adb root`, unproven here.
  Midnight detection covers the risk.
- **Android in hosted CI.** Nobody has checked KVM on hosted runners for
  this setup. A spike can test it once phase 3 lands.
- **iOS, WebKit matrices, remote targets, a per-surface package split.**

## Settled questions

| Question | Answer |
| --- | --- |
| Visibility | Public |
| Node 26 everywhere first | Yes. The app PRs come before verify's first release. |
| Package token for private apps | `GITHUB_TOKEN` with `packages: read`; no PAT, no org secret |
| The heavy lock in project-template | Proposed |
| Daily run alerts | ntfy, the home server's existing channel |
| Journeys home | Proposed: beside each app's adapter |
