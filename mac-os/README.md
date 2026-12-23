# macOS
Dotfiles for macOS environment.

- Terminal:
  - [Ghostty](https://ghostty.org/) as terminal
  - Fish as shell

![Terminal](assets/terminal.png)

Ghostty's config is shared with Linux from `common/ghostty/config`, managed at
`~/.config/ghostty/config`, and uses native macOS window decorations. Ghostty
launches the login shell, so set Homebrew's Fish as the login shell. The
Linux-only GTK options in the shared config are ignored on macOS.
Ghostty's default macOS shortcuts already use `Cmd` (for example `Cmd+C`,
`Cmd+V`, `Cmd+T`).

[herdr](https://herdr.dev/) settings and keybindings are shared with Linux from
`common/herdr/config.toml`, managed at `~/.config/herdr/config.toml`. Apply
edits to a running session with `herdr server reload-config`.

- IDE:
  - [Zed](https://zed.dev/) as the default IDE
  - Terminal is also using Starship and Fish

![Cursor and Zed](assets/vscode.png)

## Setup Dotfiles

Run these commands in Bash. The repository is installed at `$HOME/.dotfiles`.

1. [Install Homebrew](https://brew.sh/) and follow the PATH instructions printed
   by the installer:
   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```
2. [Install Rust](https://www.rust-lang.org/tools/install):
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
   source "$HOME/.cargo/env"
   ```
3. Install `dot`, initialize the repository, and enter the macOS directory:
   ```bash
   cargo install --git https://github.com/ubnt-intrepid/dot.git
   dot init SergioGasquez/dotfiles
   cd "$HOME/.dotfiles/mac-os"
   ```
4. Install the system packages before building the remaining Rust tools:
   ```bash
   while IFS= read -r package; do
       [ -n "$package" ] && brew install "$package"
   done < packages
   ```
5. Continue with the [Linux and macOS setup](../README.md#linux-and-macos-setup).

## Updates

The `dotfiles.upup` launch agent runs `upup_auto` once a day. It checks at login
and every hour, so a day missed while the Mac was off or offline is caught up
once, however many days have passed. It pulls and links the dotfiles, then
updates what needs no password: Homebrew formulae (herdr included), cargo
crates, rustup, espup, Pi, and uv tools. On the media server it also runs
`media_server_update` from
[dotfiles-media_server](https://github.com/SergioGasquez/dotfiles-media_server),
which updates the media apps, including their casks. That can restart them, so
the media server only runs the job from 04:00 to 06:59 and skips the day if it is
off or offline then. Other casks are left out
because they can ask for the password or quit their app, and T3 Code and Codex
because updating them can interrupt running agent sessions. If cask updates are
ready or a step failed, a dialog asks what to do and closes after 12 hours
without an answer; **Run upup** opens Ghostty with the full
[`upup`](../README.md#updates), which asks for the password when it needs it.
Enable it after linking with `dot`:

```bash
launchctl bootstrap "gui/$(id -u)" ~/Library/LaunchAgents/dotfiles.upup.plist
```

This starts the first run right away. Check the agent with
`launchctl print "gui/$(id -u)/dotfiles.upup"`, read the last run's output in
`~/Library/Logs/upup.log`, and run it again now with:

```bash
rm -f ~/.local/state/upup/last-run
launchctl kickstart "gui/$(id -u)/dotfiles.upup"
```

On the media server, outside those hours, run `upup_auto` in Fish instead.

To turn it off, run `launchctl bootout "gui/$(id -u)/dotfiles.upup"` and
`launchctl disable "gui/$(id -u)/dotfiles.upup"`.
