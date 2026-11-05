import SwiftUI
import ZettaCore

/// An image from a URL. The images stay in the shared URL cache, which the app makes large at start.
/// In Lite mode the image is decoded small. See `ScaledImage`.
struct RemoteImage: View {
    let url: String?
    var contentMode: ContentMode = .fill
    @EnvironmentObject private var app: AppModel

    var body: some View {
        if let url, let address = URL(string: url), app.lite {
            ScaledImage(url: address, maxPixels: Lite.posterPixels, contentMode: contentMode)
        } else if let url, let address = URL(string: url) {
            AsyncImage(url: address, transaction: Transaction(animation: .easeOut(duration: 0.2))) { phase in
                switch phase {
                case .success(let image): image.resizable().aspectRatio(contentMode: contentMode)
                default: Palette.surfaceHigh
                }
            }
        } else {
            Palette.surfaceHigh
        }
    }
}
