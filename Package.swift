// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ScreenshotPalette",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "ScreenshotPalette",
            path: "ScreenshotPalette",
            exclude: ["Info.plist", "ScreenshotPalette.entitlements"],
            resources: [
                .process("Assets.xcassets")
            ]
        )
    ]
)
