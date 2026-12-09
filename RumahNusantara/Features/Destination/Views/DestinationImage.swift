import SwiftUI

/// Foto destinasi. Bila `imageURL` kosong/gagal dimuat, tampil placeholder piksel berwarna wilayah.
struct DestinationImage: View {
    let destination: Destination
    var fill: Color = PixelPalette.sage

    var body: some View {
        ZStack {
            placeholder
            if let urlString = destination.imageURL, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    if let image = phase.image { image.resizable().scaledToFill() }
                }
            }
        }
        .clipped()
    }

    private var placeholder: some View {
        ZStack {
            fill
            LinearGradient(colors: [PixelPalette.white.opacity(0.35), .clear], startPoint: .top, endPoint: .bottom)
            Image(systemName: destination.symbol)
                .font(.system(size: 56, weight: .bold))
                .foregroundStyle(PixelPalette.ink.opacity(0.35))
        }
    }
}
