import SwiftUI
import AppKit

struct ScreenshotThumbnail: View {
    let item: ScreenshotItem
    let thumbnail: NSImage?
    let onDelete: () -> Void
    let onCopy: () -> Void

    @State private var isHovering = false
    @State private var showCopied = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 6) {
                // Thumbnail image
                ZStack(alignment: .bottomLeading) {
                    Group {
                        if let thumbnail = thumbnail {
                            Image(nsImage: thumbnail)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 180, height: 135)
                        } else {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 180, height: 135)
                                .overlay {
                                    ProgressView()
                                        .scaleEffect(0.7)
                                }
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.primary.opacity(0.12), lineWidth: 1)
                    )

                    // Photos library badge
                    if item.fileURL == nil {
                        Image(systemName: "photo.on.rectangle")
                            .font(.system(size: 10, weight: .semibold))
                            .padding(4)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(.ultraThinMaterial)
                            )
                            .foregroundColor(.primary)
                            .padding(4)
                    }
                }

                // Filename and date
                VStack(spacing: 2) {
                    Text(item.filename)
                        .font(.caption)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .foregroundColor(.primary)

                    Text(item.date, style: .relative)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(width: 180)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isHovering ? Color.primary.opacity(0.06) : Color.clear)
            )
            .scaleEffect(isHovering ? 1.03 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: isHovering)
            .onHover { hovering in
                isHovering = hovering
            }
            .onTapGesture {
                onCopy()
                showCopied = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    showCopied = false
                }
            }

            // Delete button (visible on hover, only for file-based items)
            if isHovering && item.canDelete {
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.white, .red)
                        .shadow(radius: 2)
                }
                .buttonStyle(.plain)
                .padding(4)
            }

            // "Copied" indicator
            if showCopied {
                Text("Copied!")
                    .font(.callout)
                    .fontWeight(.medium)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color(red: 0.15, green: 0.55, blue: 0.25)))
                    .foregroundColor(.white)
                    .transition(.opacity.combined(with: .scale))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}
