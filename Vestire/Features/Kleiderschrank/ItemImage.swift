import SwiftUI
import ImageIO
import UIKit
import DesignSystem
import VestireServices

/// Decodes downsampled thumbnails of stored photos off the main actor and keeps a small cache.
@MainActor
final class ThumbnailCache {
    static let shared = ThumbnailCache()

    private let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 150
        return cache
    }()

    func cached(_ fileName: String, maxPixelSize: Int) -> UIImage? {
        cache.object(forKey: key(fileName, maxPixelSize))
    }

    func image(for fileName: String, maxPixelSize: Int, store: ImageStore? = .shared) async -> UIImage? {
        if let hit = cached(fileName, maxPixelSize: maxPixelSize) { return hit }
        guard let url = store?.url(for: fileName) else { return nil }
        guard let image = await Self.decode(url, maxPixelSize: maxPixelSize) else { return nil }
        cache.setObject(image, forKey: key(fileName, maxPixelSize))
        return image
    }

    func removeAll() {
        cache.removeAllObjects()
    }

    private func key(_ fileName: String, _ size: Int) -> NSString {
        "\(fileName)@\(size)" as NSString
    }

    @concurrent
    private static func decode(_ url: URL, maxPixelSize: Int) async -> UIImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
            kCGImageSourceShouldCacheImmediately: true
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}

extension EnvironmentValues {
    /// Photos by file name that are already in memory. With these `ItemImage` loads nothing itself;
    /// needed for pictures made with `ImageRenderer`, which doesn't wait.
    @Entry var loadedPhotos: [String: UIImage]?
}

/// A stored clothing photo. Cut-outs (PNG with alpha) are fitted onto `VColor.card`;
/// photos saved without cut-out (JPEG) fill the frame. Shows `placeholder` if the file is missing and a
/// spinner only if loading takes noticeably long.
struct ItemImage<Placeholder: View>: View {
    let fileName: String
    var maxPixelSize = 512
    /// Background behind cut-outs; `nil` for free arrangements such as the flat-lay.
    var cutoutBackground: Color? = VColor.card
    @ViewBuilder let placeholder: () -> Placeholder

    @Environment(\.loadedPhotos) private var loadedPhotos
    @State private var loaded: UIImage?
    @State private var couldNotLoad = false

    private var image: UIImage? { loadedPhotos?[fileName] ?? loaded }
    private var isMissing: Bool { loadedPhotos != nil || couldNotLoad }
    private var isCutout: Bool { fileName.hasSuffix(".png") }

    var body: some View {
        ZStack {
            if let image {
                if isCutout {
                    if let cutoutBackground { cutoutBackground }
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .padding(cutoutBackground == nil ? 0 : VSpacing.s)
                } else {
                    VColor.card.overlay {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    }
                }
            } else if isMissing {
                placeholder()
            } else {
                PhotoLoadingView()
            }
        }
        .clipped()
        .task(id: fileName) {
            guard loadedPhotos == nil else { return }
            loaded = ThumbnailCache.shared.cached(fileName, maxPixelSize: maxPixelSize)
            if loaded == nil {
                loaded = await ThumbnailCache.shared.image(for: fileName, maxPixelSize: maxPixelSize)
            }
            couldNotLoad = loaded == nil
        }
    }
}

/// Empty photo area. The spinner comes after 0.3 s, so quick loads don't flicker.
struct PhotoLoadingView: View {
    @State private var showsSpinner = false

    var body: some View {
        VColor.card
            .overlay { if showsSpinner { ProgressView().accessibilityHidden(true) } }
            .task {
                try? await Task.sleep(for: .milliseconds(300))
                showsSpinner = true
            }
    }
}

#Preview("Light · fehlende Datei", traits: .sizeThatFitsLayout) {
    ItemImage(fileName: "fehlt.png") {
        VColor.brandSubtle.overlay { Image(systemName: "tshirt").foregroundStyle(VColor.actionPrimary) }
    }
    .frame(width: 160, height: 160)
    .clipShape(RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
    .padding()
    .background(VColor.background)
}

#Preview("Dark · fehlende Datei", traits: .sizeThatFitsLayout) {
    ItemImage(fileName: "fehlt.png") {
        VColor.brandSubtle.overlay { Image(systemName: "tshirt").foregroundStyle(VColor.actionPrimary) }
    }
    .frame(width: 160, height: 160)
    .clipShape(RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
    .padding()
    .background(VColor.background)
    .preferredColorScheme(.dark)
}
