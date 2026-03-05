import Foundation
import AppKit
import Photos

enum ScreenshotSource: Equatable {
    case file(URL)
    case photos(String) // PHAsset localIdentifier
}

struct ScreenshotItem: Identifiable, Equatable {
    let id: String
    let source: ScreenshotSource
    let date: Date
    let filename: String
    let deviceName: String?

    // File-based init (local Mac screenshots)
    init(url: URL) {
        self.id = url.absoluteString
        self.source = .file(url)
        self.filename = url.lastPathComponent
        self.deviceName = nil

        let attributes = try? FileManager.default.attributesOfItem(atPath: url.path)
        self.date = (attributes?[.creationDate] as? Date) ?? Date.distantPast
    }

    // Photos-based init (iPhone/iPad screenshots via iCloud Photos)
    init(asset: PHAsset) {
        self.id = "photos://\(asset.localIdentifier)"
        self.source = .photos(asset.localIdentifier)
        self.date = asset.creationDate ?? Date.distantPast
        self.deviceName = nil

        // Build a descriptive filename
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd 'at' HH.mm.ss"
        self.filename = "Screenshot \(formatter.string(from: self.date))"
    }

    var fileURL: URL? {
        if case .file(let url) = source { return url }
        return nil
    }

    func loadThumbnail(size: CGSize = CGSize(width: 200, height: 200)) -> NSImage? {
        switch source {
        case .file(let url):
            return loadFileThumbnail(url: url, size: size)
        case .photos(let identifier):
            return loadPhotosThumbnail(identifier: identifier, size: size)
        }
    }

    private func loadFileThumbnail(url: URL, size: CGSize) -> NSImage? {
        guard let image = NSImage(contentsOf: url) else { return nil }
        return resizeImage(image, to: size)
    }

    private func loadPhotosThumbnail(identifier: String, size: CGSize) -> NSImage? {
        let results = PHAsset.fetchAssets(withLocalIdentifiers: [identifier], options: nil)
        guard let asset = results.firstObject else { return nil }

        var resultImage: NSImage?
        let options = PHImageRequestOptions()
        options.isSynchronous = true
        options.deliveryMode = .highQualityFormat
        options.isNetworkAccessAllowed = true

        PHImageManager.default().requestImage(
            for: asset,
            targetSize: CGSize(width: size.width * 2, height: size.height * 2),
            contentMode: .aspectFit,
            options: options
        ) { image, _ in
            resultImage = image
        }

        return resultImage
    }

    private func resizeImage(_ image: NSImage, to size: CGSize) -> NSImage {
        let thumbnail = NSImage(size: size)
        thumbnail.lockFocus()
        let aspectRatio = image.size.width / image.size.height
        var drawRect: CGRect
        if aspectRatio > 1 {
            let height = size.width / aspectRatio
            drawRect = CGRect(x: 0, y: (size.height - height) / 2, width: size.width, height: height)
        } else {
            let width = size.height * aspectRatio
            drawRect = CGRect(x: (size.width - width) / 2, y: 0, width: width, height: size.height)
        }
        image.draw(in: drawRect, from: .zero, operation: .copy, fraction: 1.0)
        thumbnail.unlockFocus()
        return thumbnail
    }

    func copyToClipboard() {
        switch source {
        case .file(let url):
            guard let image = NSImage(contentsOf: url) else { return }
            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            pasteboard.writeObjects([image])

        case .photos(let identifier):
            let results = PHAsset.fetchAssets(withLocalIdentifiers: [identifier], options: nil)
            guard let asset = results.firstObject else { return }

            let options = PHImageRequestOptions()
            options.isSynchronous = true
            options.deliveryMode = .highQualityFormat
            options.isNetworkAccessAllowed = true

            PHImageManager.default().requestImage(
                for: asset,
                targetSize: PHImageManagerMaximumSize,
                contentMode: .default,
                options: options
            ) { image, _ in
                guard let image = image else { return }
                let pasteboard = NSPasteboard.general
                pasteboard.clearContents()
                pasteboard.writeObjects([image])
            }
        }
    }

    func moveToTrash() throws {
        switch source {
        case .file(let url):
            try FileManager.default.trashItem(at: url, resultingItemURL: nil)
        case .photos:
            // Can't trash Photos library items from here
            break
        }
    }

    var canDelete: Bool {
        if case .file = source { return true }
        return false
    }

    static func == (lhs: ScreenshotItem, rhs: ScreenshotItem) -> Bool {
        lhs.id == rhs.id
    }
}
