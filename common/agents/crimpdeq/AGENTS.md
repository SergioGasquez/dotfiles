# Crimpdeq workspace

Crimpdeq is an open-source portable force sensor for climbing and rehabilitation. Each child directory is an independent repository, so run commands from the affected repository, not this workspace root. When a repository has its own `AGENTS.md`, follow it.

## Repositories

- `crimpdeq-pcb` is the canonical PCB, designed in tscircuit. The KiCad revisions (V1 to V3) exist only at their release tags.
- `crimpdeq-board` and `crimpdeq-tscircuit` are archived and replaced by `crimpdeq-pcb`, so don't edit them.

## Branches and publishing

- Implement on a task branch in each affected repository, created from a freshly fetched `main` (see the `git` skill). An existing branch for the same task can be reused.
- An implementation request lets you commit the scoped changes and push with `git push -u origin HEAD`, unless I ask for local-only work. Check that `origin` is `crimpdeq/<repo>` first. It doesn't cover force-pushing, merging, releases, or opening PRs. Audits, reviews, and discussions don't include commits or pushes.
- Report implementation, checks, commit, and push status separately. Missing hardware or a blocked push doesn't stop the local work.

## Pull requests

After opening a PR, keep working on it until CI passes and Codex has no addressable comments left:

- Fix CI failures the PR caused. Report failures that also happen on `main` instead of fixing them.
- Fix valid, in-scope Codex comments, reply with a reason on the ones you leave, and resolve threads the branch already addresses. Comment `@codex review` after pushing fixes.
- Stop after three review rounds, or if Codex hasn't responded 15 minutes after a request, and report what's left.

## Hardware compatibility

`crimpdeq-pcb`, `crimpdeq-firmware`, and `crimpdeq-case` only work together within the same major version. When working on one, use the latest release of the others with the same major version as the reference. `crimpdeq-platform` and `crimpdeq-grips` aren't versioned with them.

## Cross-repository changes

- Changes to BLE behavior, pin assignments, dimensions, controls, calibration, or assembly affect several repositories. Keep firmware, app, PCB, case, platform, and book in sync, or report the follow-ups.
- Take shared values from their source instead of copying numbers between repositories:
  - Electrical and physical PCB design: `crimpdeq-pcb/index.circuit.tsx`, with its `lib/` and `imports/`
  - Enclosure dimensions and placement: `crimpdeq-case/case/`
  - Platform fit: `crimpdeq-platform/platform/crimpdeq_reference.scad`
  - User-facing behavior: the implementation repositories, documented in `crimpdeq-book`
- Only update dependencies, lockfiles, fabrication files, or release assets when the task needs it, because they are hard to review and affect what gets manufactured.

## Checks

- Firmware: format and build with the pinned toolchain in `rust-toolchain.toml`.
- App: `dart format`, `flutter analyze`, and `flutter test` on the changed code.
- PCB: `npm run verify`, and `npm run fab` after design changes.
- Book: `mdbook build`.
- Case, grips, and platform: run the checks in their `AGENTS.md`.
- These checks don't prove electrical, RF, fit, strength, calibration, or BLE behavior. Ask before testing on hardware, and report physical validation as pending.
