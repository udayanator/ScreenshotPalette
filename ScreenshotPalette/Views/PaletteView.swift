import SwiftUI

struct PaletteView: View {
    @ObservedObject var store: ScreenshotStore
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: 8) {
                Image(systemName: "camera.viewfinder")
                    .font(.body)
                    .foregroundColor(.secondary)
                Text("Recent Screenshots")
                    .font(.system(.body, weight: .semibold))
                Spacer()
                Text("\u{2303}\u{2325}S")
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.primary.opacity(0.08)))
                    .foregroundColor(.secondary)

                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .help("Dismiss (Esc)")
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 10)

            Divider()

            if store.screenshots.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 36))
                        .foregroundColor(.secondary)
                    Text("No screenshots found")
                        .font(.body)
                        .foregroundColor(.secondary)
                    Text("Screenshots in \(store.screenshotDirectory.lastPathComponent) will appear here")
                        .font(.subheadline)
                        .foregroundColor(.secondary.opacity(0.7))
                }
                .frame(maxWidth: .infinity, minHeight: 160)
                .padding()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(store.screenshots) { item in
                            ScreenshotThumbnail(
                                item: item,
                                thumbnail: store.thumbnailCache[item.id],
                                onDelete: {
                                    withAnimation {
                                        store.deleteScreenshot(item)
                                    }
                                },
                                onCopy: {
                                    item.copyToClipboard()
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 10)
                }
            }

            Divider()

            // Footer
            HStack {
                Text("Click to copy \u{2022} Hover to delete")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                if store.photosAccessGranted {
                    Toggle(isOn: Binding(
                        get: { store.includePhotosLibrary },
                        set: { newValue in
                            store.includePhotosLibrary = newValue
                            store.refresh()
                        }
                    )) {
                        Label("Photos", systemImage: "icloud.and.arrow.down")
                            .font(.caption)
                    }
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .help(store.includePhotosLibrary ? "Hide Photos library screenshots" : "Show Photos library screenshots")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .frame(minWidth: 420, maxWidth: 920)
        .background(VisualEffectView())
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct VisualEffectView: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .hudWindow
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}
