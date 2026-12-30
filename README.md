<div align="justify">

<p align="center"><img src="docs/icone.png" width="128" alt="ClickFix icon"></p>

# ClickFix: right click on the wired Apple Mouse (OpenCore Legacy Patcher)

[![Intel x86_64](https://img.shields.io/badge/arch-Intel%20x86__64-0071C5)](#download-and-installation)
[![IOKit](https://img.shields.io/badge/IOKit-555555?logo=apple&logoColor=white)](https://developer.apple.com/documentation/iokit)
[![Last update](https://img.shields.io/github/last-commit/evandrosantos-codes/clickfix-mouse-macos?label=updated)](https://github.com/evandrosantos-codes/clickfix-mouse-macos/commits/main)
[![License: all rights reserved](https://img.shields.io/badge/license-all%20rights%20reserved-lightgrey)](LICENSE)
[![macOS 15+](https://img.shields.io/badge/macOS-15%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![OpenCore Legacy Patcher](https://img.shields.io/badge/OpenCore%20Legacy%20Patcher-compatible-8A2BE2)](https://github.com/dortania/OpenCore-Legacy-Patcher)
[![Shell](https://img.shields.io/badge/Shell-4EAA25?logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Swift](https://img.shields.io/badge/Swift-F05138?logo=swift&logoColor=white)](https://www.swift.org)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-0071E3?logo=swift&logoColor=white)](https://developer.apple.com/xcode/swiftui/)
[![Tests](https://img.shields.io/github/actions/workflow/status/evandrosantos-codes/clickfix-mouse-macos/tests.yml?label=tests)](https://github.com/evandrosantos-codes/clickfix-mouse-macos/actions/workflows/tests.yml)
[![Version 1.0](https://img.shields.io/badge/version-1.0-d5333b)](#download-and-installation)

A macOS menu bar app that enables **secondary click on the right side of the wired Apple Mouse** (Mighty Mouse)
and keeps it enabled, even after the mouse is unplugged and plugged in again.

> IMPORTANT: 
> **Using [OpenCore Legacy Patcher](https://github.com/dortania/OpenCore-Legacy-Patcher)?** This note is for you.
> ClickFix was made for computers running OpenCore Legacy Patcher on which the right button of the wired
> Apple Mouse does not work: the right side performs a normal click instead of a secondary click.

> NOTE: 
> The app's interface is currently not in English. Menu and window labels are translated below.

## Contents

- [The problem](#the-problem)
- [How ClickFix solves it](#how-clickfix-solves-it)
- [Download and installation](#download-and-installation)
- [Usage](#usage)
- [Building from source](#building-from-source)
- [Architecture](#architecture)
- [Limitations](#limitations)
- [Author](#author)
- [License](#license)

## The problem

On the wired Apple Mouse, the right button may perform the same click as the left one, and macOS goes back to its
saved setting when the mouse is reconnected. Without secondary click, context menus cannot be reached with the mouse.

## How ClickFix solves it

The mouse is handled by Apple's own driver (class `AppleHIDMouse`), which assigns the button functions inside the
kernel, before any app receives the click. Instead of intercepting events, ClickFix changes the function of the
right side (`Button2`) directly in that driver.

- **Applies and verifies:** writes the value and reads it back to confirm that the mouse accepted it.
- **Reapplies automatically:** checks every 3 seconds, which covers reconnecting the cable.
- **Does not intercept clicks:** it does not monitor what you do and does not use the Accessibility permission.
- **Reverts on quit:** the mouse goes back to the macOS setting.

```mermaid
flowchart LR
    U[Menu or Settings] --> M[AppModel]
    T((Every 3 s)) --> M
    M --> D[MouseDriver]
    D -->|IOKit: Button2| K[AppleHIDMouse<br/>kernel driver]
```

<a id="download-e-instalação"></a>

## Download and installation

| System | File |
|---|---|
| macOS 15 or later, Intel processor | [**ClickFix.dmg**](https://github.com/evandrosantos-codes/clickfix-mouse-macos/releases/latest/download/ClickFix.dmg) (0.5 MB) |

1. Open `ClickFix.dmg` and drag **ClickFix** to the **Applications** folder.
2. Open ClickFix. It is signed locally, without a paid Apple certificate, so macOS may block the first launch.
   In that case, go to **System Settings → Privacy & Security → Open Anyway**.
3. In the window that appears, turn on **Open at Login** if you want it to start with your computer.

## Usage

ClickFix lives in the menu bar, with no Dock icon. A filled mouse icon means it is on.

| Item | Function |
|---|---|
| Secondary click on the right side | Turns it on or off. When off, both sides perform a normal click |
| Settings… | Opens the window with the mouse status and the **Open at Login** option |
| Quit ClickFix | Quits and restores the macOS mouse setting |

On first run the window opens by itself. Later, open the app again or use **Settings…**.

## Building from source

The Command Line Tools are enough (`xcode-select --install`), without the full Xcode.

```bash
git clone https://github.com/evandrosantos-codes/clickfix-mouse-macos.git
cd clickfix-mouse-macos
./build.sh
```

The script builds for your Mac's own architecture, generates the icon, signs the app and creates `ClickFix.dmg`.

## Architecture

| File | Responsibility |
|---|---|
| `Sources/main.swift` | Menu bar icon, menu and window |
| `Sources/AppModel.swift` | State, periodic reapplication and open at login (`SMAppService`) |
| `Sources/MouseDriver.swift` | Reading and writing to the driver through IOKit |
| `Sources/SettingsView.swift` | Settings window in SwiftUI |
| `Resources/` | `Info.plist` and icon generator |
| `build.sh` | Build, signing and `.dmg` creation |

## Limitations

- Works with mice handled by the `AppleHIDMouse` driver, such as the wired Apple Mouse. It does not apply to the Magic Mouse or other brands.
- The published `.dmg` is for Intel Macs. On Apple Silicon you need to build from source, and that combination has not been tested.
- It depends on internal behavior of Apple's driver, which may change in future macOS versions.

## Keywords

OpenCore Legacy Patcher · OpenCore-Patcher · OCLP · macOS Sequoia on old Mac · iMac 2015 · wired Apple Mouse · Mighty Mouse ·
right click not working · right button · secondary click fix

## License

Copyright (c) 2026 Evandro Santos. All rights reserved. See the terms in [LICENSE](LICENSE).

</div>
