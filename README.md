# Screenshot Palette

A lightweight Mac menu bar app that gives you instant access to your recent screenshots. No more digging through Desktop or Finder — just press a shortcut and pick the one you need.

## Features

- **Global shortcut (Ctrl+Option+S)** — opens a floating palette from anywhere
- **Click to copy** — click any screenshot thumbnail to copy it to your clipboard
- **Hover to delete** — hover over a thumbnail to reveal the delete button (moves to Trash)
- **iCloud Photos integration** — optionally shows screenshots from your iPhone/iPad (requires iCloud Photos sync)
- **Auto-updates** — new screenshots appear automatically as you take them
- **Menu bar app** — lives in your menu bar, no Dock icon clutter
- **Native & fast** — built with Swift and SwiftUI, under 1MB

## Requirements

- macOS 14 (Sonoma) or later
- Accessibility permission (for global keyboard shortcut)
- Photos permission (optional, for iPhone/iPad screenshots)

## Installation

1. Unzip `ScreenshotPalette-v1.0.0.zip`
2. Drag `ScreenshotPalette.app` to your Applications folder
3. **Right-click** the app and select **Open** (required first time, since the app is unsigned)
4. Click **Open** in the macOS Gatekeeper dialog
5. The app will appear in your menu bar (camera viewfinder icon)
6. Grant **Accessibility** access when prompted (System Settings → Privacy & Security → Accessibility → toggle Screenshot Palette ON)
7. Optionally grant **Photos** access to see iPhone/iPad screenshots

## Usage

| Action | How |
|--------|-----|
| Open palette | Press **Ctrl+Option+S** (⌃⌥S) anywhere, or click the menu bar icon |
| Copy a screenshot | Click on its thumbnail |
| Delete a screenshot | Hover over it and click the **X** button |
| Toggle Photos library | Use the **Photos** toggle switch in the footer |
| Dismiss palette | Press **Escape** or click the **X** in the header |

## How It Works

- Monitors your macOS screenshot directory (Desktop by default, or your custom location)
- Shows the 10 most recent screenshots sorted by date
- Optionally queries your Photos library for screenshots taken on other Apple devices (requires iCloud Photos to be enabled and synced)
- Uses a floating panel that doesn't steal focus from your current app

## Building from Source

```bash
git clone <repo-url>
cd ScreenshotPalette
swift build -c release
```

The binary will be at `.build/release/ScreenshotPalette`.

## Project Structure

```
ScreenshotPalette/
├── ScreenshotPaletteApp.swift        # App entry point, menu bar setup
├── AppDelegate.swift                 # Global hotkey, floating panel management
├── Models/
│   └── ScreenshotItem.swift          # Screenshot model (file & Photos sources)
├── Views/
│   ├── PaletteView.swift             # Main palette layout
│   └── ScreenshotThumbnail.swift     # Individual thumbnail card
├── Services/
│   ├── ScreenshotStore.swift         # Screenshot discovery & caching
│   ├── ScreenshotWatcher.swift       # File system monitoring (FSEvents)
│   └── HotkeyManager.swift           # Global keyboard shortcut (CGEvent tap)
└── Package.swift
```

## License

MIT
