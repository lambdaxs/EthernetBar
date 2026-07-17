<div align="center">
  <img src="Resources/AppIcon-1024.png" width="128" height="128" alt="EthernetBar app icon">
  <h1>EthernetBar</h1>
  <p><strong>A tiny, native Ethernet status monitor for the macOS menu bar.</strong></p>

  [![macOS 13+](https://img.shields.io/badge/macOS-13%2B-111111?logo=apple)](https://www.apple.com/macos/)
  [![Swift 5.10](https://img.shields.io/badge/Swift-5.10-F05138?logo=swift&logoColor=white)](https://www.swift.org/)
  [![License: MIT](https://img.shields.io/badge/License-MIT-2ea44f.svg)](LICENSE)
  ![No telemetry](https://img.shields.io/badge/telemetry-none-blue)

  **English** · [简体中文](README.zh-CN.md) · [Français](README.fr.md)
</div>

EthernetBar fills a small gap in macOS: the menu bar shows Wi-Fi status, but not the state of a wired LAN connection. It adds an unobtrusive icon that immediately tells you whether any Ethernet interface has a physical link, then reveals useful interface details with one click.

## At a glance

| Connected | Disconnected |                   detail                   |
|:---:|:---:|:------------------------------------------:|
| ![Connected Ethernet menu bar icon](Images/normal.png) | ![Disconnected Ethernet menu bar icon](Images/abort.png) | ![Ethernet detail view](Images/detail.png) |
| `<···>` — at least one physical link is active | `<·/·>` — Ethernet interfaces exist, but all links are down | show detail infos |

## Features

- Accurate physical-link detection for built-in, USB and Thunderbolt Ethernet adapters
- A distinct monochrome menu bar glyph for connected, disconnected and unavailable states
- Automatic aggregation across multiple Ethernet interfaces
- Per-interface link status and manual interface selection
- Live upload and download throughput
- IPv4, IPv6 and MAC address display with one-click copy
- Wired-path internet availability indicator
- Launch at login
- Runtime language switching: English, Simplified Chinese, French, Russian, Japanese and Korean
- Native SwiftUI/AppKit implementation with no third-party runtime dependencies
- No accounts, analytics, telemetry or traffic-history storage

## Install and use

### Install a local build

1. Download and open the latest DMG, or build it locally with `./scripts/build-dmg.sh`.
2. Drag `EthernetBar.app` onto the `Applications` shortcut.
3. Open EthernetBar. It runs as a menu bar accessory and does not appear in the Dock.
4. If macOS blocks an unsigned local build, open **System Settings → Privacy & Security** and choose **Open Anyway**.

### Read the status

- `<···>` means at least one detected Ethernet interface has an active physical link.
- `<·/·>` means Ethernet hardware is present, but none of its physical links is active.
- `?` means no Ethernet interface is currently detected.

Click the icon to select an interface and inspect its link state, current transfer speeds and addresses. Enable **Launch at Login** from the same panel if desired.

> EthernetBar distinguishes a physical cable link from internet reachability. A cable may be connected while the upstream network or internet remains unavailable.

## How it works

EthernetBar deliberately avoids treating `IFF_UP` or `IFF_RUNNING` as a cable connection: on macOS those flags can remain set while the physical link is inactive.

1. `SystemConfiguration` discovers Ethernet-class interfaces and their display names and hardware addresses.
2. `getifaddrs` reads interface flags, IP addresses and byte counters.
3. A small C bridge queries `SIOCGIFMEDIA`; only `IFM_AVALID + IFM_ACTIVE` is considered a confirmed physical link.
4. Byte-counter deltas sampled once per second provide current upload and download rates.
5. `NWPathMonitor` reports wired-path internet availability independently of physical-link state.
6. The menu bar summary is connected when **any** Ethernet interface has an active physical link.

```text
SystemConfiguration ── interface metadata ─┐
getifaddrs ── addresses and counters ──────┼─> NetworkMonitor ─> SwiftUI panel
SIOCGIFMEDIA ── physical link state ───────┤                  └> menu bar glyph
NWPathMonitor ── internet availability ────┘
```

All processing happens locally. EthernetBar does not inspect packet contents, contact a backend, or retain usage history.

## Build from source

Requirements:

- macOS 13 Ventura or later
- Xcode 15 or later with the command-line tools
- Swift 5.10 or later
- Python 3 and Pillow only when regenerating the application icon

```bash
git clone git@github.com:lambdaxs/EthernetBar.git
cd EthernetBar
./scripts/build-app.sh
open dist/EthernetBar.app
```

To create a Universal 2 drag-to-install disk image:

```bash
./scripts/build-dmg.sh
```

The scripts compile a Universal 2 application for Apple Silicon and Intel Macs, bundle the icon and apply an ad-hoc local signature. For frictionless public distribution, sign with an Apple Developer ID certificate and notarize the app.

For development, open `Package.swift` in Xcode. Package tests cover physical-link and aggregate-state behavior:

```bash
swift test
```

## Project structure

```text
Sources/EthernetBar/    SwiftUI UI, monitoring and interface models
Sources/CEthernetLink/  C bridge for SIOCGIFMEDIA physical-link queries
Tests/                  State and aggregation tests
Resources/              App icon and Info.plist
Images/                 Real menu bar screenshots used by this README
scripts/                App packaging and icon preparation
```

## Contributing

Issues and pull requests are welcome. Please keep changes focused, preserve the local-only privacy model, and verify the app on real Ethernet hardware when changing link detection.

## License

EthernetBar is available under the [MIT License](LICENSE).
