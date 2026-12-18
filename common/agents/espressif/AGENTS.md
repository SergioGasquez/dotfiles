# Espressif development

These instructions apply to `esp-rs` repositories, forks, and test projects under this directory.

## Branches and publishing

- `esp-rs` repositories live in `esp-rs/`, with `origin` as my fork and `upstream` as `esp-rs/<repo>`. Check the actual remotes before pushing, because test projects don't follow this layout.
- Implement every issue on a task branch from a freshly fetched `upstream/main`, even for lockfile-only changes, following the `git` skill. `main` only mirrors upstream.
- An implementation request lets you commit the scoped changes and push the branch with `git push -u origin HEAD`, unless I ask for local-only work. It doesn't cover force-pushing, merging, releases, opening PRs, or pushing to `upstream`, since those are visible to other maintainers. Audits, reviews, and discussions don't include commits or pushes.
- Report implementation, checks, commit, and push status separately, so a local fix isn't mistaken for a pushed one.

## References

- For chip or peripheral behavior, check the [Technical Reference Manual](https://www.espressif.com/en/support/documents/technical-documents). [ESP-IDF](https://github.com/espressif/esp-idf) and its [docs](https://docs.espressif.com/projects/esp-idf/en/latest/) are useful secondary references, but its C implementation may differ from Rust.
- For espflash image formats, flashing, reset, and target detection, compare with [esptool](https://github.com/espressif/esptool) and its [docs](https://docs.espressif.com/projects/esptool/en/latest/).
- Add a PR number to a changelog entry only once the PR exists.

## esp-hal

- `documentation/DEVELOPER-GUIDELINES.md` covers API and driver changes, feature gating, generated metadata, and docs conventions.
- Keep stable APIs compatible, because esp-hal is past 1.0. If a change has to break one, explain the impact and ask first.
- Don't edit changelog files. esp-hal takes changelog and migration-guide entries from the PR description, as described in `.github/PULL_REQUEST_TEMPLATE.md` and `documentation/CONTRIBUTING.md`. When drafting or reviewing a PR, include those entries and say whether a migration guide is needed, which is whenever user code has to change.

## espflash

- `espflash` and `cargo-espflash` follow SemVer. Their public surface is the library API, CLI arguments and defaults, config files, and machine-readable output. The library's `cli` module (behind the default `cli` feature) is excluded: it only serves the two binaries and has no SemVer guarantees, so its Rust API can change in any release. Before a breaking change, explain the impact and ask whether a major release is planned, and prefer additive or deprecating alternatives. In reviews, a breaking change that wasn't announced is blocking.

## HIL runs

- When drafting, suggesting, or reviewing a PR, say which `/hil` command should run, or that none is needed. Use `documentation/HIL-GUIDE.md` in esp-hal and `.github/HIL.md` in espflash. Only suggest the command unless I ask you to post it, because posting it starts a public CI run.
- Runs on the remote Espressif HIL rig through `<chip>-hil` probe-rs presets don't need confirmation. Follow the `hil-tests` skill.

## Checks

- A change is done when the documented checks pass for the affected crates, chips, features, and toolchains. Report what you couldn't cover.
- Local hardware is available, but ask before using it, because it depends on the board and wiring I set up. Name the board, chip, and connection, wait for me to confirm, then run the commands yourself. Hardware-dependent behavior stays unverified until it runs on a device, but finish static review and builds while you wait.
