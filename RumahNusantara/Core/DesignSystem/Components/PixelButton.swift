import SwiftUI

/// Tombol RPG yang "tenggelam" ke bayangannya saat ditekan.
struct PixelButtonStyle: ButtonStyle {
    enum Variant { case primary, sage, sky, peach, yellow }

    var variant: Variant = .primary
    var expands: Bool = true

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        Body(configuration: configuration, variant: variant, expands: expands)
    }

    private struct Body: View {
        let configuration: ButtonStyleConfiguration
        let variant: Variant
        let expands: Bool
        @Environment(\.isEnabled) private var isEnabled

        private var fill: Color {
            switch variant {
            case .primary: PixelPalette.ink
            case .sage: PixelPalette.sage
            case .sky: PixelPalette.sky
            case .peach: PixelPalette.peach
            case .yellow: PixelPalette.yellow
            }
        }
        private var foreground: Color { variant == .primary ? PixelPalette.panel : PixelPalette.ink }
        private var shadow: Color { variant == .primary ? PixelPalette.muted : PixelPalette.ink }

        var body: some View {
            let pressed = configuration.isPressed
            configuration.label
                .pixelText(.labelLg, color: foreground)
                .multilineTextAlignment(.center)
                .padding(.vertical, 14)
                .padding(.horizontal, 16)
                .frame(maxWidth: expands ? .infinity : nil, minHeight: 48)
                .background(fill)
                .overlay(Rectangle().strokeBorder(PixelPalette.ink, lineWidth: 2))
                .background(
                    Rectangle()
                        .fill(shadow)
                        .offset(x: pressed ? 1 : 4, y: pressed ? 1 : 4)
                )
                .offset(x: pressed ? 3 : 0, y: pressed ? 3 : 0)
                .padding(.trailing, 4)
                .padding(.bottom, 4)
                .opacity(isEnabled ? 1 : 0.55)
                .animation(.linear(duration: 0.06), value: pressed)
        }
    }
}

extension ButtonStyle where Self == PixelButtonStyle {
    static func pixel(_ variant: PixelButtonStyle.Variant = .primary, expands: Bool = true) -> PixelButtonStyle {
        PixelButtonStyle(variant: variant, expands: expands)
    }
}
