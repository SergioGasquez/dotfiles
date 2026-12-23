# Dotfiles
Cozy repository where I store my dotfiles:
- [Linux (Arch Linux)](linux)
- [macOS](mac-os)
- [Windows](windows)
- [Pi coding agent](common/pi)
- [Media server](https://github.com/SergioGasquez/dotfiles-media_server)

Linux and Windows are installed in a dual boot environment, see [Installation Guide](InstallationGuide.md) for instructions.

## [Linux (Arch Linux)](linux)

![Linux](assets/linux.png)

## [macOS](mac-os)

![macOS](assets/mac-os.png)

## [Windows](windows)

![Windows](assets/windows.png)

## Linux and macOS setup

After the platform setup steps in the [Linux](linux#setup-dotfiles) or
[macOS](mac-os#setup-dotfiles) README, run these commands in Bash from the
repository root:

1. Install the extra crates, preserving any arguments on each line:
   ```bash
   cd "$HOME/.dotfiles"
   while IFS= read -r line; do
       read -r -a crate_args <<< "$line"
       cargo install "${crate_args[@]}"
   done < common/rust/crates
   ```
2. Install the Espressif Rust toolchains and generate the export file used by
   Fish:
   ```bash
   espup install
   ```
3. Install [Pi](https://pi.dev/docs/latest/quickstart#install) and link it
   into `~/.local/bin`, so programs that do not read the Fish config (such as
   `hc` workers) also find it:
   ```bash
   curl -fsSL https://pi.dev/install.sh | sh
   ln -s ~/.pi/agent/bin/pi ~/.local/bin/pi
   ```
   Do not install a distribution `pi` package alongside it; an older
   `/usr/bin/pi` shadows this install for those programs.
4. Regenerate the Fish completions:
   ```bash
   espup completions fish > common/shell/espup.fish
   espflash completions fish > common/shell/espflash.fish
   ```
   `cargo-espflash` completions must still be added to Fish's `cargo`
   completions manually; avoid appending them more than once.
5. Check that all managed links are correct:
   ```bash
   dot -v check
   ```

### Updates

Run `upup` in Fish to update everything. It first fast-forwards
`~/.dotfiles` from `origin/main` (only on `main`, never merging local work),
runs `dot link` for new mappings, and reloads systemd user units. Changes to
`upup` itself apply from the next shell. On Linux it then updates pacman and
AUR packages (paru), removes orphaned dependencies, and updates global npm
packages and firmware (fwupd). On macOS it updates Homebrew packages. On both it then
updates the cargo crates, rustup, espup, Pi and its extensions, uv tools,
herdr, T3 Code, and Codex, and regenerates the Fish completions. Every step
runs even if an earlier one fails, and the failed steps are listed at the end.
The shared steps are in `common/shell/upup.fish`. Part of it also runs daily,
from a systemd timer on [Linux](linux#updates) and a launch agent on
[macOS](mac-os#updates).

### herdr

[`common/herdr/config.toml`](common/herdr/config.toml) is managed at
`~/.config/herdr/config.toml` and makes the herdr TUI send agent finished and
needs-attention notifications through Ghostty for background workspaces. Apply
edits to a running server with `herdr server reload-config`.

Install the Pi integration so the herdr TUI reopens Pi sessions in their panes
after a server restart or reboot (run `herdr` once after boot to restore). It
writes the unmanaged, ignored `common/pi/extensions/herdr-agent-state.ts`:

```bash
herdr integration install pi
```

The Herdr app reopens Pi sessions after a power off too. Herdr Core restarts
each pane's lost program as a shell in its last folder, and
[`config.fish`](common/shell/config.fish) runs `pi --session` there for the
session that [`herdr-resume.ts`](common/pi/extensions/herdr-resume.ts) recorded
in `~/.pi/agent/herdr-terminals/<terminal>`. Quitting Pi yourself forgets the
session; a power off or closed pane does not. Inside Herdr terminals,
`config.fish` also sets `PI_PROGRAM_STATUS=1`, so a Pi resumed at boot
reports its status and shows in the agents panel.

The Herdr app's [`settings.json`](common/herdr-app/settings.json) and
`keys.json` ([macOS](mac-os/herdr-app/keys.json),
[Linux](linux/herdr-app/keys.json)) are managed in `~/.config/herdr-app`.
`keys.json` replaces Herdr's default keys, so each platform file holds all of
them. Like Zed's project and Git panels, `Cmd+Shift+E` / `Cmd+Shift+G`
(`Ctrl+Shift+E` / `Ctrl+Shift+G` on Linux, where split down moves to
`Ctrl+Shift+D`) toggle the Files and Changes panels through the `zed-tabs` mod.
Terminals use Ghostty's font and size, Alt+Backspace (`Ctrl+Backspace` on Linux) deletes
a word as in Ghostty, and `Cmd+K` clears the screen on macOS.
The app applies edits at once and writes setting changes made in the app, such
as zoom, through the links.

The [`my-main`](common/herdr-app/layouts/my-main.json) layout and its
[mods](common/herdr-app/mods) are linked too. They are clones of Herdr's shipped
mods, so they don't get Herdr's updates to the originals:

- `zed-tabs`: the tab bar, plus the `files` and `changes` key commands. Changes
  opens as wide as the terminal so diff lines fit; Files and Changes each keep
  their own dragged width.
- `zed-files`: the Files panel with Zed's VSCode Dark Modern syntax colors,
  rendered Markdown (with a Source switch) and image previews. Local text files
  are editable: `Cmd+S` (`Ctrl+S` on Linux) or Save writes them, and Discard
  reloads them. A save fails instead of overwriting a file that changed on disk.
  Files on other machines and files over 400 KB open read-only.
- `split-changes`: the Changes panel with side-by-side diffs that fit the panel;
  drag the divider to resize the sides, double-click it to reset. A diff with
  only additions or only removals shows one column. Long lines wrap, and each
  pair of lines is as tall as its longer side. Double-click a file to edit it in
  the Files panel.
- `space-folders`: the spaces list with folders, copied from
  [herdr-space-folders](https://github.com/jankeesvw/herdr-space-folders)
  (`cb83ff4`, built on Herdr's `spaces` 0.1.10). Folders are saved per machine
  in `~/.config/herdr-space-folders.json`, which is not managed. Each machine
  shows its own folders: this computer's folders and spaces come first, then
  each other machine's under its name, so a folder named alike on two machines
  shows twice.

Herdr doesn't notice edits made through the linked mod folders; switch to
another layout and back to reload them:
`herdr-app do layout.switch --name main && herdr-app do layout.switch --name my-main`.
`Cmd+Shift+L` (`Ctrl+Shift+L` on Linux) cycles through every layout, so it
only comes back to `my-main` after a full cycle. Herdr only loads icons and images from inside `~/.config/herdr-app`, so
the linked mods use the shipped mods' icons, and `zed-files` previews an image
from a copy in Herdr's `data/` folder. Herdr writes `gpui-kit.d.ts` and
`jsconfig.json` into each mod folder; they are ignored. Herdr keeps runtime
state, such as panel width and which panel is open, in `layouts/.state`, which
is not managed. It notifies by default: it plays a sound and posts a
notification when an agent finishes or needs attention while its terminal is
not in view.

### Private hosts

`common/ssh/config` holds only generic SSH settings and includes
`~/.dotfiles-private/ssh/*`. Host names, users, IPs, and jump hosts live in the
private `dotfiles-private` repository; SSH ignores the include when that clone is
missing:

```bash
gh repo clone SergioGasquez/dotfiles-private "$HOME/.dotfiles-private"
```

### Remote probe-rs

`$HOME/.probe-rs.toml` defines `<chip>-hil` presets that connect to
`ssh://hil-<chip>:3000`. Keep the private details out of this repository:

- Each `hil-<chip>` host alias, with its user and jump host, is defined in
  `dotfiles-private` (see [Private hosts](#private-hosts)).
- `PROBE_RS_REMOTE_TOKEN` is set in `dotfiles-private/shell/env.fish`;
  `config.fish` sources every `~/.dotfiles-private/shell/*.fish`.

Then run `probe-rs <command> --preset esp32c6-hil`, or set
`PROBE_RS_CONFIG_PRESET` for tools such as `esp-devtool`.
