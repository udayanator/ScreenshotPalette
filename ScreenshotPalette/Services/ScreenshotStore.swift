import Foundation
import AppKit
import Combine
import Photos

@MainActor
class ScreenshotStore: ObservableObject {
    @Published var screenshots: [ScreenshotItem] = []
    @Published var thumbnailCache: [String: NSImage] = [:]
    @Published var photosAccessGranted = false
    @Published var includePhotosLibrary = true

    private let maxItems = 10
    private(set) var screenshotDirectory: URL

    init() {
        self.screenshotDirectory = ScreenshotStore.findScreenshotDirectory()
        requestPhotosAccess()
        loadScreenshots()
    }

    static func findScreenshotDirectory() -> URL {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        process.arguments = ["read", "com.apple.screencapture", "location"]

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()

        do {
            try process.run()
            process.waitUntilExit()

            if process.terminationStatus == 0 {
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                if let path = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
                   !path.isEmpty {
                    let expandedPath = NSString(string: path).expandingTildeInPath
                    let url = URL(fileURLWithPath: expandedPath)
                    if FileManager.default.fileExists(atPath: url.path) {
                        return url
                    }
                }
            }
        } catch {}

        return FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first!
    }

    private func requestPhotosAccess() {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        switch status {
        case .authorized, .limited:
            photosAccessGranted = true
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] newStatus in
                DispatchQueue.main.async {
                    self?.photosAccessGranted = (newStatus == .authorized || newStatus == .limited)
                    self?.loadScreenshots()
                }
            }
        default:
            photosAccessGranted = false
        }
    }

    func loadScreenshots() {
        var allItems: [ScreenshotItem] = []

        // 1. Local file-based screenshots (Mac)
        allItems.append(contentsOf: loadFileScreenshots())

        // 2. Photos library screenshots (iPhone/iPad via iCloud Photos)
        if photosAccessGranted && includePhotosLibrary {
            allItems.append(contentsOf: loadPhotosScreenshots())
        }

        // Sort by date (newest first)
        allItems.sort { $0.date > $1.date }

        // Deduplicate: if a Photos item has same timestamp (within 1s) as a file item, skip it
        var seenTimestamps = Set<Int>()
        var deduplicated: [ScreenshotItem] = []
        for item in allItems {
            let ts = Int(item.date.timeIntervalSince1970)
            if seenTimestamps.contains(ts) && item.fileURL == nil {
                continue
            }
            seenTimestamps.insert(ts)
            deduplicated.append(item)
        }

        let items = Array(deduplicated.prefix(maxItems))
        self.screenshots = items

        for item in items where thumbnailCache[item.id] == nil {
            let itemCopy = item
            Task.detached {
                let thumbnail = itemCopy.loadThumbnail()
                await MainActor.run {
                    self.thumbnailCache[itemCopy.id] = thumbnail
                }
            }
        }
    }

    private func loadFileScreenshots() -> [ScreenshotItem] {
        let fm = FileManager.default
        guard let contents = try? fm.contentsOfDirectory(
            at: screenshotDirectory,
            includingPropertiesForKeys: [.creationDateKey],
            options: [.skipsHiddenFiles]
        ) else { return [] }

        return contents.filter { url in
            let filename = url.lastPathComponent
            let ext = url.pathExtension.lowercased()
            let isImage = ["png", "jpg", "jpeg", "tiff"].contains(ext)
            let isScreenshot = filename.hasPrefix("Screenshot") ||
                               filename.hasPrefix("Screen Shot") ||
                               filename.hasPrefix("CleanShot")
            return isImage && isScreenshot
        }
        .map { ScreenshotItem(url: $0) }
    }

    private func loadPhotosScreenshots() -> [ScreenshotItem] {
        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        fetchOptions.fetchLimit = maxItems
        fetchOptions.predicate = NSPredicate(
            format: "(mediaSubtypes & %d) != 0",
            PHAssetMediaSubtype.photoScreenshot.rawValue
        )

        let results = PHAsset.fetchAssets(with: .image, options: fetchOptions)
        var items: [ScreenshotItem] = []
        results.enumerateObjects { asset, _, _ in
            items.append(ScreenshotItem(asset: asset))
        }
        return items
    }

    func deleteScreenshot(_ item: ScreenshotItem) {
        guard item.canDelete else { return }
        do {
            try item.moveToTrash()
            screenshots.removeAll { $0.id == item.id }
            thumbnailCache.removeValue(forKey: item.id)
        } catch {
            print("Failed to delete screenshot: \(error)")
        }
    }

    func refresh() {
        loadScreenshots()
    }
}
