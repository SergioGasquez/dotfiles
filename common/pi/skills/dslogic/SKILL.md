---
name: dslogic
description: >
  Capture and analyse digital signals with the DreamSourceLab DSLogic U2Basic logic analyser
  (LA) from the command line with `dslcap`. Use when the user mentions the DSLogic, DSView, a
  logic analyser or LA, or when a change needs real waveform evidence: pin timing, clock
  dividers, pulse widths, PWM/RMT/LEDC output, or bus traffic (UART, SPI, I2C).
---

# DSLogic U2Basic logic analyser

## Tooling

- Device: DSLogic U2Basic, USB `2a0e:0031` (U2Basic revision with the newer FPGA).
- Mainline `sigrok-cli`/libsigrok does **not** support the U2Basic. Do not try it.
- Use `dslcap` (https://github.com/SunJun8/dslcap). It is not on `PATH`:
  `~/.local/src/dslcap/build/dslcap`. It is built against the DSView 1.3.2 source in
  `~/.local/src/DSView-1.3.2` and loads FPGA firmware from `/usr/share/DSView/res`.
- DSView (GUI) cannot be driven by an agent on Wayland. Don't ask the user to export from it; use
  `dslcap`.
- Only one program can claim the device. If `dslcap` reports `Unable to claim USB interface` and
  falls back to the demo device (exit 3), DSView is open (`pgrep -a DSView`): ask the user to close
  it.
- Before capturing, confirm with the user which LA channel is wired to which signal and that the
  grounds are connected. If unknown, capture all 16 channels and look for the active one.

## Capture

```bash
DSLCAP=~/.local/src/dslcap/build/dslcap
$DSLCAP info                                          # modes, rates, depth
$DSLCAP capture -o cap.bin -c 0-15 -r 100M -n 1M      # 10 ms, all channels, buffer mode
$DSLCAP capture -o cap.bin -c 0 -r 100M -n 4M --trigger 0:r --pos 1 --timeout 120
```

- Buffer mode (default) does 100 MS/s on all 16 channels, 4 Mi samples per channel. Stream mode
  (`--stream`) is limited by USB: 20 MHz at 16 channels, 100 MHz at 3 channels. Use it only to
  cross-check suspected buffer-mode artifacts.
- `-t 20ms` sets the length instead of `-n`. `--vth` sets the threshold (default 1.6 V, for 3.3 V
  logic).
- Triggers: `--trigger CH:TYPE` with `r`, `f`, `e` (either edge), `0`, `1`. `--pos` is the
  pre-trigger percentage. Raise `--timeout` when waiting for an event.
- To capture something another command produces (for example a test run), start the triggered
  capture in the background first, then run the command, then `wait`:
  `($DSLCAP capture ... > dslcap.log 2>&1; echo "exit $?" >> dslcap.log) & sleep 3; <command>; wait`
- Exit codes: 0 ok, 1 bad arguments, 2 no device, 3 capture failed.
- Keep captures and scratch files in a `/tmp` directory and delete them when done.

## Output and analysis

`cap.bin` is sample-major: each sample is `unitsize` bytes, little-endian, and bit k is LA channel
k. `cap.bin.json` holds `samplerate`, `samples`, `unitsize`, `channels` and `trigger_sample`. Read
`unitsize` from the JSON (`-c 0-2` gives `unitsize` 1, `-c 0-15` gives 2).

Measure timing with numpy (one sample is 10 ns at 100 MS/s):

```python
import json, numpy as np
m = json.load(open("cap.bin.json"))
s = np.fromfile("cap.bin", dtype={1: "u1", 2: "<u2", 4: "<u4"}[m["unitsize"]])
for ch in m["channels"]:
    b = (s >> ch) & 1
    e = np.flatnonzero(np.diff(b)) + 1                      # edge sample indices
    if len(e):
        w = np.diff(e)                                      # pulse widths in samples
        print(ch, len(e), dict(zip(*np.unique(w, return_counts=True))))
```

- Compare edge positions against a model of the expected waveform; a width histogram shows
  jitter and fractional-divider patterns directly.
- For protocol decoding, `sigrok-cli` can read the file
  (`-i cap.bin -I binary:numchannels=<8*unitsize>:samplerate=<rate> -P uart:rx=0:baudrate=...`), but
  it is not installed. Ask before installing it.
- For evidence in PRs or reviews, render the relevant edges with matplotlib to PNG. `gh` cannot
  upload attachments: either give the user the files to drag into the comment, or, if asked to post,
  host them on a separate asset branch in the user's fork through the GitHub API and link them at a
  fixed commit.

## Debugging an empty or wrong capture

Prove the measurement chain before blaming the code under test:

1. Flash a trivial firmware that toggles the same GPIO (for example every 10 µs) and capture it. No
   edges means wiring, channel, ground or threshold, not the peripheral.
2. Check that the firmware is actually running (serial output, or a reset after flashing).
3. If edges have a suspicious fixed period (for example a power of two in samples), cross-check with
   `--stream` before trusting buffer-mode data.
4. USB trouble (device not enumerating, analyser reconnecting) on a shared hub: ask the user to
   replug or move the analyser to a direct USB 3 port.

## ESP boards

- Flash and reset by serial path (`/dev/serial/by-id/usb-Espressif_USB_JTAG_serial_debug_unit_<MAC>-if00`),
  not `/dev/ttyACMx`, when several boards are connected. Confirm the chip with
  `espflash board-info`.
- Some boards stay in ROM download mode (`boot:0x4`) after `espflash flash`, so nothing runs and the
  capture is flat. Run `espflash reset --port <port>` and wait about 1 s before capturing.
- A loop script keeps iterations cheap: build, flash, reset, sleep, capture, print the width
  histogram. Parametrise the firmware with a constant that the script edits with `sed`.
- To compare against old behaviour, apply the old code in the working tree, capture, and restore it
  with `git checkout <file>`; or build against an `upstream/main` worktree in `/tmp`.
