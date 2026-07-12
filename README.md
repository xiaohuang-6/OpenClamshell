# OpenClamshell

Keep your MacBook open for its keyboard, trackpad, Touch ID, camera, microphones, and speakers while using only an external display.

OpenClamshell is a small, native macOS command-line tool that can disable the built-in display without closing the lid and restore it automatically when the external display is physically disconnected.

## Why this exists

macOS supports closed-display mode, but it does not provide a built-in equivalent of Windows' “Show only on display 2” while the MacBook remains open. Lowering brightness to zero only turns off the backlight: the display remains part of the desktop and WindowServer continues to manage it.

OpenClamshell performs a real display disable and watches the physical DisplayPort/HDMI hot-plug signal. The hardware signal matters because CoreGraphics can retain a disconnected external monitor as an online “ghost display” after the built-in panel has been disabled.

## Features

- Truly disables the built-in display while the lid remains open
- Preserves the MacBook keyboard, trackpad, Touch ID, camera, microphones, and speakers
- Automatically restores the built-in display after a physical disconnect
- Continues recovery checks after sleep and wake
- Refuses to disable the built-in display unless an external display is physically connected
- Runs as a lightweight native Apple Silicon background process
- Requires no root access, NVRAM changes, kernel extensions, or network access
- Provides `mac-screen-on` and `mac-screen-off` compatibility commands

## Requirements

- Apple Silicon MacBook
- macOS 13 or later
- Xcode Command Line Tools
- An external display connected over USB-C/DisplayPort or HDMI

The initial implementation was developed and hardware-tested on a 14-inch M1 Max MacBook Pro running macOS Tahoe with a USB-C DisplayPort monitor.

## Install from source

```bash
git clone https://github.com/xiaohuang-6/OpenClamshell.git
cd OpenClamshell
./scripts/install.sh
```

The installer builds the release binary, places it in `~/.local/bin`, creates compatibility aliases, and starts the per-user LaunchAgent.

Make sure `~/.local/bin` is in your shell `PATH`.

## Usage

Disable the built-in display:

```bash
openclamshell off
```

Restore it:

```bash
openclamshell on
```

Inspect the current state:

```bash
openclamshell status
```

The compatibility commands are also available:

```bash
mac-screen-off
mac-screen-on
```

The watcher starts automatically after installation. To run it manually:

```bash
openclamshell watch
```

## Safety behavior

`openclamshell off` checks both the CoreGraphics display list and the physical IOKit connection state. If an external display is not physically connected, it leaves the built-in display enabled.

The watcher checks the physical hot-plug state every two seconds. If the external cable is removed while the built-in display is disabled, recovery is retried until the built-in display returns. It does not monitor keyboard or pointer input and does not require Input Monitoring permission.

If recovery does not occur after a macOS update, reconnect the external display and run `openclamshell on`, or restart the Mac.

## Uninstall

```bash
./scripts/uninstall.sh
```

The uninstaller attempts to restore the built-in display, then removes the binary, aliases, and LaunchAgent.

## How it works

- CoreGraphics identifies online built-in and external displays.
- The private `CGSConfigureDisplayEnabled` function changes the enabled state because macOS has no public equivalent.
- IOKit reads the physical DisplayPort/HDMI HPD state instead of trusting CoreGraphics after a disconnect.
- A per-user LaunchAgent runs the watcher without root privileges.

See [SECURITY.md](SECURITY.md) for the private API and security model.

## Known limitations

- Private macOS APIs can change without notice.
- USB-C/DisplayPort is the best-tested connection type.
- Some docks may keep HPD asserted after the monitor is physically disconnected.
- The tool is not sandboxed or eligible for the Mac App Store because it uses a private API.
- Intel Macs have not been tested.

Hardware reports and focused pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
