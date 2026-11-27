# NanoPress

<p align="center">
  <img src="AppIcon.png" alt="NanoPress Logo" width="128" height="128">
</p>

<p align="center">
  <strong>Lightning-fast, privacy-first image and PDF compression utility for macOS.</strong><br>
  Reduce file sizes without compromising visual quality, running 100% locally on your Mac.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-14.0+-blue.svg" alt="macOS 14.0+">
  <img src="https://img.shields.io/badge/Swift-5.9+-orange.svg" alt="Swift 5.9+">
  <img src="https://img.shields.io/badge/version-1.0.0-green.svg" alt="Version 1.0.0">
  <img src="https://img.shields.io/badge/License-Apache%202.0-blue.svg" alt="License: Apache-2.0">
</p>

---

## 🚀 Why NanoPress?

In an era of bloated files and slow uploads, **NanoPress** offers a streamlined solution for designers, developers, photographers, and content creators. Whether you need to optimize web assets, shrink heavy PDF reports for email, or reclaim gigabytes of disk space, NanoPress delivers maximum compression with minimal effort.

Unlike web-based compressors, your sensitive documents and private photos **never leave your Mac**. Everything is processed on-device with zero cloud uploads, zero telemetry, and blazing-fast Swift concurrency.

---

## ✨ Features

- 🖼️ **Intelligent Image Compression** - Drastically compress `JPG`, `PNG`, `HEIC`, and `TIFF` files using hardware-accelerated Apple CoreGraphics and ImageIO engines.
- 📄 **Dual PDF Optimization Modes** - Choose between **Standard Mode** (balanced high visual fidelity) and **Aggressive Mode** (maximum file reduction for email & archiving).
- ⚡ **Batch Processing & Concurrency** - Drag and drop hundreds of files at once. NanoPress processes them in parallel across multi-core Apple Silicon and Intel CPUs.
- 🎛️ **Granular Quality Control** - 1-click presets (*Low 50%*, *Medium 75%*, *High 90%*) or a precise custom compression slider.
- 📂 **Flexible Output Management** - Choose between in-place overwriting with backup safety or exporting directly to a designated output folder.
- 🧊 **Frost Design System** - Gorgeous liquid glassmorphism interface with dark mode support, translucent materials, and dynamic gradients tinted to your macOS accent color.
- 👁️ **Native Quick Look** - Press Spacebar on any queued or completed file for an instant full-resolution preview.
- ⌨️ **Power-User Keyboard Shortcuts** - `⌘O` to browse, `⌘R` to compress, `Space` for Quick Look, and `⌘?` for in-app User Guide.
- 🔒 **Privacy First** - 100% on-device processing. No network calls, no analytics, no external servers.

---

## 📥 Installation

### Option 1: Download Release (Recommended)
1. Download the latest release from [Releases](https://github.com/AkshayKrGupta/NanoPress/releases)
2. Open the `NanoPress.dmg` file
3. Drag **NanoPress** into your **Applications** folder
4. Launch from Applications or Spotlight

### Option 2: Build from Source
```bash
# Clone the repository
git clone https://github.com/AkshayKrGupta/NanoPress.git
cd NanoPress

# Build universal release binary and package .app bundle
./scripts/build_app.sh

# Run the app
open NanoPress.app
```

---

### ⚠️ Troubleshooting: "Apple could not verify..." Error
Since this app is open-source and not notarized through Apple's paid developer program, macOS Gatekeeper may show a warning when opening for the first time:

**Method 1 (Recommended):**
1. Open **Finder** and navigate to your `Applications` folder.
2. **Right-click** (or Control-click) on `NanoPress.app`.
3. Select **Open** from the context menu.
4. Click **Open** on the dialog.

**Method 2 (Terminal):**
```bash
xattr -cr /Applications/NanoPress.app
```

---

## ⌨️ Keyboard Shortcuts

| Shortcut | Action |
| :--- | :--- |
| **`⌘ + O`** | Browse and add files |
| **`⌘ + R`** | Start compression queue |
| **`Space`** | Quick Look preview for selected file |
| **`⌘ + Delete`** | Remove selected file from queue |
| **`⌘ + ?`** | Open interactive User Guide |
| **`⌘ + W`** | Close window |
| **`⌘ + Q`** | Quit NanoPress |

---

## 🛠️ Tech Stack & Architecture

- **Language:** [Swift 5.9+](https://developer.apple.com/swift/)
- **UI Framework:** [SwiftUI](https://developer.apple.com/xcode/swiftui/) + AppKit
- **Graphics & PDF:** `ImageIO`, `CoreGraphics`, `PDFKit`
- **Design Framework:** [Frost Design System](DESIGN_SYSTEM.md)
- **Concurrency:** Swift Actors (`CompressionManager`), `async/await`, TaskGroup

---

## 🤝 Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for details on branching, commit guidelines, and issue templates.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feat/AmazingFeature`)
3. Commit your Changes using convention (`git commit -m '(feature) Add new image format'`)
4. Push to the Branch (`git push origin feat/AmazingFeature`)
5. Open a Pull Request against `dev`

---

## 📝 License & Security

- Distributed under the **Apache 2.0 License**. See [LICENSE](LICENSE) for details.
- For privacy information, see [PRIVACY.md](PRIVACY.md).
- For vulnerability reports, see [SECURITY.md](SECURITY.md).

---

<p align="center">
  Made with ❤️ for macOS by <a href="https://github.com/AkshayKrGupta">Akshay Kumar Gupta</a>
</p>
