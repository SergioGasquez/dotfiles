# Crimpdeq workspace

These instructions apply to projects under `$HOME/Documents/Crimpdeq`.

## Product overview

Crimpdeq is an open-source portable force sensor for climbing and rehabilitation. This workspace
contains its software, electronics, mechanical design, and documentation.

## Projects

- `crimpdeq-firmware`: Rust firmware for sensing, calibration, power management, and BLE.
- `crimpdeq-app`: Flutter client for BLE connection, calibration, measurements, and charts.
- `crimpdeq-pcb`: canonical PCB, designed in tscircuit (`index.circuit.tsx`), and its PCBWay
  fabrication package. The KiCad revisions (V1 to V3) live only at their release tags. Follow its
  nested `AGENTS.md`.
- `crimpdeq-case`: parametric OpenSCAD enclosure. Its nested `AGENTS.md` defines geometry
  invariants and validation.
- `crimpdeq-book`: mdBook source for user, assembly, calibration, firmware, and PCB documentation.
- `crimpdeq-board`: legacy board repository. Confirm that it is the intended target before editing;
  prefer `crimpdeq-pcb` unless directed otherwise.
- `crimpdeq-platform`: A parametric OpenSCAD platform for isometric finger training for Crimpdeq.
- `crimpdeq-grips`: parametric OpenSCAD finger training grips (Prometheus, Sisyphus) rebuilt from
  OpenGrips, with a hand measuring page and an mdBook. Its nested `AGENTS.md` defines its checks.
- `crimpdeq-tscircuit`: archived; its history is merged into `crimpdeq-pcb`. Do not edit it.

## Branch workflow

- For implementation work, follow the branching workflow in the `git` skill at
  `$HOME/.pi/agent/skills/git/SKILL.md`. Audits, reviews, discussion, and naming-only requests
  do not require branch creation, commits, or pushes.
- Use a task branch in each affected repository, never `main`. New task branches start from the
  fetched canonical remote's `main`; existing branches for the same task can continue.
- Implementation requests grant standing permission to verify, commit the scoped changes, and
  push the task branches with `git push -u origin HEAD`, unless the user requests local-only work.
  Verify that `origin` is `crimpdeq/<repo>` before publishing. This does not
  authorize force-pushing, merging, releases, or PR creation.
- Completion includes the affected project's checks below and fixes to regressions introduced by
  the change. Report local implementation, validation, commit, and push status separately;
  unavailable hardware or publication does not block independent local work.

## Pull request review

- After opening a PR, monitor it until Codex posts its review and CI finishes. If Codex has not
  responded 15 minutes after a review request, stop waiting and report the PR as awaiting review.
- CI should be green and must not be broken by the PR. If a check fails, inspect its logs: fix failures caused by the PR, and report
  failures that also occur on `main` or are unrelated to the change instead of fixing them.
- Address each Codex comment that is valid and within scope; reply on the ones left unaddressed
  with the reason.
- Resolve review threads whose comments are already addressed by the current branch.
- After pushing fixes, comment `@codex review` on the PR to retrigger the review, then repeat
  this loop until no addressable comments remain or Codex posts no new comments, and CI is not
  broken by the PR. Stop after three review rounds and report the remaining comments.

## Version compatibility

- `crimpdeq-pcb`, `crimpdeq-firmware`, and `crimpdeq-case` are coupled and compatible only within
  the same major version; for example, `crimpdeq-pcb@v1.0.0` does not work with
  `crimpdeq-case@v2.0.0`.
- When working with one version of these projects, use the latest release of the others with the
  same major version as the reference; for example, `crimpdeq-pcb@v2.0.0` pairs with
  `crimpdeq-firmware@v2.1.0` when that is the latest `v2` firmware release.
- `crimpdeq-platform` and `crimpdeq-grips` are excluded from this version coupling.

## Working across the workspace

- The parent contains independent repositories and local design work; run project commands from
  the affected child repository, not the workspace root.
- Do not move work between repositories or update dependencies, lockfiles, fabrication files, or
  release assets unless required by the task.
- For revision-specific component choices, dimensions, or pin assignments, use the affected
  project's current source and documentation; keep those details out of this workspace-level file.
- Interface sources of truth:
  - PCB electrical and physical design: `crimpdeq-pcb/index.circuit.tsx`, with its `lib/` and
    `imports/`
  - Enclosure dimensions and placement: `crimpdeq-case/case/`
  - Platform fit reference: `crimpdeq-platform/crimpdeq_reference.scad`; platform parameters and
    structural assertions: `crimpdeq-platform/dynamometer_dimensions.scad`
  - User-facing behavior and setup: implementation repositories, reflected in `crimpdeq-book`
- Keep firmware, app, PCB, case, platform, and book assumptions synchronized when BLE behavior,
  pin assignments, dimensions, controls, calibration, or assembly changes.
- Derive mechanical interfaces from shared source geometry; do not copy unexplained dimensions
  between the PCB, enclosure, and platform.
- Digital checks do not validate electrical, RF, fit, strength, calibration, or BLE behavior on
  hardware or printed parts. Identify the physical setup and obtain operation confirmation before
  hardware testing; report physical validation still pending.

## Verification

- Firmware changes: use the repository's pinned Rust/ESP toolchain for formatting and builds.
- App code changes: use Dart formatting plus focused `flutter analyze` and `flutter test` checks.
- PCB changes: follow `crimpdeq-pcb/AGENTS.md`; `npm run verify` must pass, and `npm run fab`
  after design changes.
- Case: follow `crimpdeq-case/AGENTS.md` and run its collision checks after geometry changes.
- Grips changes: follow `crimpdeq-grips/AGENTS.md` (STEP comparison, STL checks, `mdbook build docs`).
- Platform geometry changes: run the relevant OpenSCAD assertions/exports; these do not replace
  physical fit or proof-load validation.
- Book documentation changes: run `mdbook build`.
