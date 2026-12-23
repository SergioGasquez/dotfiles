# Linux (Arch Linux)
Dotfiles for Arch Linux environment.

- Terminal:
  - [Ghostty](https://ghostty.org/) as terminal
  - [Starship](https://starship.rs/) as prompt
  - Fish as shell

![Terminal](assets/terminal.png)

Ghostty's config is shared with macOS from `common/ghostty/config`, managed at
`~/.config/ghostty/config`, based on
[davidgasquez/dotfiles](https://github.com/davidgasquez/dotfiles/blob/main/terminal/ghostty/config),
and uses a GTK title bar and window controls. Ghostty launches the login shell,
so set Fish with `chsh -s /usr/bin/fish`. New Ghostty windows start in the home
directory; tabs and splits can still inherit their parent directory. Press
`Ctrl+W` to close the current Ghostty tab.
After linking with `dot`, install Ghostty with `paru --needed -S ghostty` if
not installing the full package list.

[herdr](https://herdr.dev/) settings and keybindings are shared with macOS from
`common/herdr/config.toml`, managed at `~/.config/herdr/config.toml`. Apply
edits to a running session with `herdr server reload-config`.

Install the herdr TUI, then the Herdr app, which also installs herdr-core
(`hc`). All three go into `~/.local/bin`:

```bash
curl -fsSL https://herdr.dev/install.sh | sh
curl -fsSL https://releases.herdr.dev/app/install.sh | sh
```

`herdr update` updates the TUI and `hc update` updates herdr-core; the app
keeps herdr-core current, and rerunning its installer updates the app.

- IDE:
  - [Zed](https://zed.dev/) as the default IDE, with [Cursor](https://www.cursor.com/) and [VS Code](https://code.visualstudio.com/) also installed
  - Terminal is also using Starship and Fish

![Cursor and Zed](assets/vscode.png)

## Setup Dotfiles

This setup assumes the Linux steps in the
[Installation Guide](../InstallationGuide.md) are complete. Run these commands
in Bash. The repository is installed at `$HOME/.dotfiles`.

1. [Install Rust](https://www.rust-lang.org/tools/install):
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
   source "$HOME/.cargo/env"
   ```
2. Install `dot`, initialize the repository, and enter the Linux directory:
   ```bash
   cargo install --git https://github.com/ubnt-intrepid/dot.git
   dot init SergioGasquez/dotfiles
   cd "$HOME/.dotfiles/linux"
   ```
3. Install the system packages before building the remaining Rust tools:
   ```bash
   paru --needed -S - < packages
   ```
4. Remove the unwanted packages that are installed (`-R` aborts on any
   missing target):
   ```bash
   comm -12 <(pacman -Qq | sort) <(sort packages-to-delete) | paru --noconfirm -R -
   ```
5. Continue with the [Linux and macOS setup](../README.md#linux-and-macos-setup).

## Wayland

GNOME runs on Wayland. Two managed files keep apps off XWayland:

- `~/.config/environment.d/wayland.conf` sets
  `ELECTRON_OZONE_PLATFORM_HINT=auto`, so Electron apps (Cursor, VS Code,
  ChatGPT, Rambox, T3 Code) run natively. It applies after logging out and
  back in.
- `~/.config/spotify-flags.conf` passes the Ozone Wayland flags to Spotify,
  which ignores the Electron variable. It applies the next time Spotify starts.

Run `xlsclients` to list the apps still using XWayland.

`xdg-desktop-portal-gnome` handles screen sharing (OBS, browser meetings) and
file pickers. `ydotool` replaces `xdotool` for scripted typing and clicks. Its
daemon needs write access to `/dev/uinput`. Instead of joining the `input`
group, which would also allow reading every keyboard and mouse, grant the
logged-in user access to `/dev/uinput` only and load `uinput` at boot:

```bash
sudo install -m 644 udev/70-uinput-uaccess.rules /etc/udev/rules.d/
sudo install -m 644 modules-load.d/uinput.conf /etc/modules-load.d/
sudo modprobe uinput
sudo udevadm control --reload
sudo udevadm trigger --action=change --sysname-match=uinput
systemctl --user enable --now ydotool
```

## Updates

`upup` (see [Updates](../README.md#updates)) also lists `.pacnew` and
`.pacsave` files to merge with `pacdiff`, and says when a kernel update needs a
reboot.

`upup.timer` runs `upup_auto` once a day, catching up at boot if the machine
was off. It pulls and links the dotfiles the same way, then updates the tools
that need no root: cargo crates, rustup, espup, Pi, uv tools, and herdr. T3 Code and Codex are left out, because their updates
restart background services and can interrupt running agent sessions. It then
checks for repo and AUR updates (`checkupdates` from `pacman-contrib` and
`paru -Qua`). If there are updates, failures, or a pending reboot, it shows a
notification; click **Run upup** to open Ghostty with the full `upup`, which
asks for the sudo password. Enable it after linking with `dot`:

```bash
systemctl --user daemon-reload
systemctl --user enable --now upup.timer
```

Check the next run with `systemctl --user list-timers upup.timer`, start one
now with `systemctl --user start upup`, and read its output with
`journalctl --user -u upup`.

## DNS

Use `systemd-resolved` so Tailscale MagicDNS and NetworkManager VPN split DNS
(for example `~espressif.cn` on the Brno VPN) work together. Without it,
Tailscale overwrites `/etc/resolv.conf` and VPN-only hostnames do not resolve.

```bash
sudo systemctl enable --now systemd-resolved
sudo ln -sf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
sudo systemctl restart NetworkManager tailscaled
```

Keep `dhcpcd` disabled (`sudo systemctl disable --now dhcpcd`): NetworkManager
already handles DHCP, and `dhcpcd` overwrites `/etc/resolv.conf`.

Check per-link DNS with `resolvectl dns`. If the DHCP-provided DNS servers are
in `100.64.0.0/10`, Tailscale blocks them. In that case, set the connection's
DNS to the router with
`nmcli con mod "<connection>" ipv4.ignore-auto-dns yes ipv4.dns <router-ip>`.
