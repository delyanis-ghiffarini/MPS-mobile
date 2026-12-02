import SwiftUI

/// Bar HP/XP bersegmen: track `#F8F4EA`, border 2px, blok isi `#C7D8B5` / `#F3E3A6`.
struct PixelProgressBar: View {
    let value: Int
    let total: Int
    var fill: Color = PixelPalette.sage

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<max(total, 1), id: \.self) { index in
                Rectangle()
                    .fill(index < value ? fill : Color.clear)
                    .overlay(Rectangle().strokeBorder(index < value ? PixelPalette.ink.opacity(0.35) : Color.clear, lineWidth: 1))
            }
        }
        .padding(3)
        .frame(height: 22)
        .background(PixelPalette.canvas)
        .overlay(Rectangle().strokeBorder(PixelPalette.ink, lineWidth: 2))
        .accessibilityElement()
        .accessibilityValue("\(value) dari \(total)")
    }
}
