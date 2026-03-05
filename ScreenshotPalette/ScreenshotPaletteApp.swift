import SwiftUI

@main
struct ScreenshotPaletteApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        MenuBarExtra("Screenshot Palette", systemImage: "camera.viewfinder") {
            Button("Show Palette (\u{2303}\u{2325}S)") {
                appDelegate.togglePalette()
            }

            Divider()

            Button("Quit Screenshot Palette") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}
