import SwiftUI

/// Pesan inline: error (default) atau sukses.
struct PixelBanner: View {
    let message: String
    var isSuccess = false

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.xs) {
            Text(isSuccess ? "✓" : "!")
                .pixelText(.labelMd, color: isSuccess ? PixelPalette.ink : .white)
                .frame(width: 20, height: 20)
                .background(isSuccess ? PixelPalette.yellow : PixelPalette.error)
                .overlay(Rectangle().strokeBorder(PixelPalette.ink, lineWidth: isSuccess ? 2 : 0))
            Text(message)
                .pixelText(.bodySm)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelFrame(fill: isSuccess ? PixelPalette.sage : PixelPalette.errorContainer, border: 2, shadow: 0)
        .accessibilityElement(children: .combine)
    }
}
