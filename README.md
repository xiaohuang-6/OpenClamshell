<div align="center">

# OpenClamshell

**Open lid. External display only.**

[![CI](https://img.shields.io/github/actions/workflow/status/xiaohuang-6/OpenClamshell/ci.yml?branch=main&style=flat-square&label=build)](https://github.com/xiaohuang-6/OpenClamshell/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/xiaohuang-6/OpenClamshell?style=flat-square)](https://github.com/xiaohuang-6/OpenClamshell/releases/latest)
![Platform](https://img.shields.io/badge/macOS-13%2B-111827?style=flat-square&logo=apple)
![Apple Silicon](https://img.shields.io/badge/Apple%20Silicon-tested-2563eb?style=flat-square)
[![License](https://img.shields.io/github/license/xiaohuang-6/OpenClamshell?style=flat-square)](LICENSE)

<img src="assets/hero.png" alt="An open MacBook with its built-in display off beside an active external monitor" width="100%">

Keep the MacBook keyboard, trackpad, Touch ID, camera, microphones, and speakers—without rendering a second desktop you do not use.

</div>

| Real display disable | Automatic recovery | Lightweight and local |
|:---:|:---:|:---:|
| The built-in panel leaves the desktop layout. | Unplug the monitor and the MacBook screen returns. | Native Swift, no sudo, no NVRAM, no network. |

## Quick start

```bash
git clone https://github.com/xiaohuang-6/OpenClamshell.git
cd OpenClamshell
./scripts/install.sh
```

Then turn off the built-in display:

```bash
openclamshell off
```

The watcher starts at login and restores the built-in display when the external cable is removed.

<p align="center">
  <img src="assets/auto-recovery.svg" alt="OpenClamshell automatic display recovery flow" width="100%">
</p>

## Commands

| Command | What it does |
|---|---|
| `openclamshell off` | Safely disable the built-in display |
| `openclamshell on` | Restore the built-in display |
| `openclamshell status` | Show logical and physical display state |
| `openclamshell watch` | Run automatic recovery in the foreground |
| `mac-screen-off` / `mac-screen-on` | Compatibility aliases |

> [!IMPORTANT]
> The safety check refuses to turn off the built-in display unless a physical external connection is detected.

## Why not set brightness to zero?

Zero brightness only switches off the backlight. The panel stays in the desktop layout, so WindowServer still manages it and windows can disappear onto the dark screen. OpenClamshell disables the display itself.

<details>
<summary><strong>How automatic recovery works</strong></summary>

CoreGraphics can retain stale display entries after repeated sleep, wake, and hot-plug cycles. OpenClamshell therefore checks the physical DisplayPort/HDMI hot-plug signal through IOKit. When the cable is removed, the watcher launches a short-lived recovery helper with a fresh WindowServer connection, restores the built-in panel, and retries if necessary.

macOS has no public API for this feature. OpenClamshell dynamically loads `CGSConfigureDisplayEnabled` and fails closed if the symbol is unavailable. It does not require root access, Input Monitoring, a kernel extension, or an internet connection. See [SECURITY.md](SECURITY.md).

</details>

## Compatibility

- Apple Silicon MacBook
- macOS 13 or later
- USB-C/DisplayPort or HDMI external display
- Xcode Command Line Tools for source installation

Tested on a 14-inch M1 Max MacBook Pro running macOS Tahoe. USB-C/DisplayPort is the best-tested path; some docks keep their physical hot-plug signal asserted after a monitor is removed.

## Uninstall

```bash
./scripts/uninstall.sh
```

The uninstaller restores the built-in display before removing the binary and LaunchAgent.

## Contributing

Hardware reports are especially useful. Include the Mac model, macOS version, connection type, and dock model when relevant. See [CONTRIBUTING.md](CONTRIBUTING.md).

If OpenClamshell fixes your setup, consider starring the repository—it helps other MacBook users find it.

## License

[MIT](LICENSE)
