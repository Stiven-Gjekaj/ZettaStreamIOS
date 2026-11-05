import ImageIO
import SwiftUI
import ZettaCore

/// An image from a URL, decoded at most `maxPixels` on its long side. Lite mode uses it, so that
/// a weak device decodes and keeps a small picture in place of the full file of a poster or a banner.
struct ScaledImage: View {
    let url: URL
    let maxPixels: Int
    var contentMode: ContentMode = .fill
    var onLoad: (Bool) -> Void = { _ in }

    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().aspectRatio(contentMode: contentMode)
            } else {
                Palette.surfaceHigh
            }
        }
        .task(id: url) {
            image = await ScaledImageLoader.shared.image(url, maxPixels: maxPixels)
            onLoad(image != nil)
        }
    }
}

/// Loads the files through the shared URL cache and keeps the small pictures in memory.
actor ScaledImageLoader {
    static let shared = ScaledImageLoader()
    private let memory = NSCache<NSString, UIImage>()

    init() {
        memory.countLimit = 300
    }

    func image(_ url: URL, maxPixels: Int) async -> UIImage? {
        let key = "\(maxPixels)|\(url.absoluteString)" as NSString
        if let kept = memory.object(forKey: key) { return kept }
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let made = Self.decode(data, maxPixels: maxPixels) else { return nil }
        memory.setObject(made, forKey: key)
        return made
    }

    /// ImageIO makes the small picture from the file and does not decode the full one.
    static func decode(_ data: Data, maxPixels: Int) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixels,
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary).map(UIImage.init(cgImage:))
    }
}
