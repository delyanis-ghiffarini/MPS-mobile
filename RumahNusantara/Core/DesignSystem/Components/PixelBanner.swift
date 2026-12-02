import SwiftUI

/// Pesan error inline.
struct PixelBanner: View {
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.xs) {
            Text("!")
                .pixelText(.labelMd, color: .white)
                .frame(width: 20, height: 20)
                .background(PixelPalette.error)
            Text(message)
                .pixelText(.bodySm)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelFrame(fill: PixelPalette.errorContainer, border: 2, shadow: 0)
        .accessibilityElement(children: .combine)
    }
}
