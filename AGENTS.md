# Dotfiles

Personal dotfiles for Linux, macOS, and Windows. `.mappings` is the source of truth for where each file is linked. Most targets are symlinks, so editing a source file changes the live configuration right away.

- Put shared configuration in `common/` and platform-only behavior in `linux/`, `mac-os/`, or `windows/`. When adding a managed file, add it to `.mappings` for every platform that should get it.
- Keep package manifests one package per line, following each file's existing naming and ordering.
- Don't commit secrets, tokens, host-specific identifiers, or private paths, because this repo is public on GitHub. Machine-specific shell configuration goes in ignored `*.local.fish` or `*.private.fish` files.
- When setup commands, packages, mappings, or user-visible behavior change, update the docs. Setup shared by Linux and macOS is in the root `README.md`, and the rest is in each platform's `README.md`.
- For privileged commands you run yourself, explain the exact action and use `pkexec` with an absolute executable path, because `sudo` can't prompt from the agent shell. Scripts in the repo keep using `sudo`.

## Editor shortcuts

A shortcut change in one editor applies to all of them, so keep `common/cursor/keybindings.json`, `common/vscode/keybindings.json`, and `common/zed/keymap.json` in sync. Translate commands and context conditions into each editor's own syntax. Every custom `Ctrl` binding needs a `Command` equivalent for macOS. If an editor can't express a binding, keep its file valid and tell me.

## Checks

- Run `fish -n` on changed Fish scripts.
- Run `dot -v check` after changing `.mappings` or managed paths. It only reports link status.
- Don't install or remove packages, run `dot init`/`dot link`, or restart services just to verify a change, because that changes this machine's setup. Tell me what you couldn't verify, especially on other platforms.
