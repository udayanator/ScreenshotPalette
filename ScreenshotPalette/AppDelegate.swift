import AppKit
import SwiftUI

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: NSPanel?
    private var hotkeyManager: HotkeyManager?
    private var watcher: ScreenshotWatcher?
    private let store = ScreenshotStore()
    private var accessibilityTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupWatcher()
        ensureAccessibilityAndSetupHotkey()
    }

    private func ensureAccessibilityAndSetupHotkey() {
        let trusted = AXIsProcessTrustedWithOptions(
            [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        )

        if trusted {
            setupHotkey()
        } else {
            // Poll until user grants accessibility (checked every 2s)
            accessibilityTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] timer in
                if AXIsProcessTrusted() {
                    timer.invalidate()
                    self?.accessibilityTimer = nil
                    DispatchQueue.main.async {
                        self?.setupHotkey()
                    }
                }
            }
        }
    }

    private func setupHotkey() {
        hotkeyManager = HotkeyManager { [weak self] in
            self?.togglePalette()
        }
    }

    private func setupWatcher() {
        watcher = ScreenshotWatcher(directory: store.screenshotDirectory) { [weak self] in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self?.store.refresh()
            }
        }
    }

    func togglePalette() {
        if let panel = panel, panel.isVisible {
            dismissPalette()
        } else {
            showPalette()
        }
    }

    private func showPalette() {
        store.refresh()

        let paletteView = PaletteView(store: store) { [weak self] in
            self?.dismissPalette()
        }

        let hostingView = NSHostingView(rootView: paletteView)
        hostingView.setFrameSize(hostingView.fittingSize)

        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: hostingView.fittingSize.width, height: hostingView.fittingSize.height),
            styleMask: [.nonactivatingPanel, .titled, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        panel.contentView = hostingView
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true

        panel.isReleasedWhenClosed = false
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 {
                self?.dismissPalette()
                return nil
            }
            return event
        }

        if let screen = NSScreen.main {
            let screenFrame = screen.visibleFrame
            let panelFrame = panel.frame
            let x = screenFrame.midX - panelFrame.width / 2
            let y = screenFrame.midY - panelFrame.height / 2 + screenFrame.height * 0.15
            panel.setFrameOrigin(NSPoint(x: x, y: y))
        }

        panel.orderFrontRegardless()
        self.panel = panel
    }

    private func dismissPalette() {
        panel?.close()
        panel = nil
    }
}
