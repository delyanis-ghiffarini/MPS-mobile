import SwiftUI

/// Badge HUD / status: persegi, border 2px, shadow 2px.
struct PixelBadge: View {
    let text: String
    var fill: Color = PixelPalette.yellow

    var body: some View {
        Text(text)
            .pixelText(.badge)
            .padding(.horizontal, Spacing.xs)
            .padding(.vertical, Spacing.xxs)
            .pixelFrame(fill: fill, border: 2, shadow: 2)
    }
}

/// Chip pilihan. Saat terpilih tombol "tenggelam" (shadow 0, bergeser 3px).
struct PixelChip: View {
    let title: String
    var fill: Color
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text((isSelected ? "▶ " : "") + title)
                .pixelText(.labelSm)
                .padding(.horizontal, Spacing.sm)
                .padding(.vertical, 10)
                .pixelFrame(fill: fill, border: 2, shadow: isSelected ? 0 : 3)
                .offset(x: isSelected ? 3 : 0, y: isSelected ? 3 : 0)
                .padding(.trailing, isSelected ? 3 : 0)   // jaga lebar total tetap
                .padding(.bottom, isSelected ? 3 : 0)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
