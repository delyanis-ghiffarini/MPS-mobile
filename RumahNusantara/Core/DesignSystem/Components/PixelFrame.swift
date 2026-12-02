import SwiftUI

/// Persegi 0px radius, opsional dengan sudut bertingkat (stepped corner) ala sprite 16-bit.
struct SteppedRectangle: InsettableShape {
    var notch: CGFloat = 0
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let n = min(notch, r.width / 2, r.height / 2)
        var p = Path()
        guard n > 0 else {
            p.addRect(r)
            return p
        }
        p.move(to: CGPoint(x: r.minX + n, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - n, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - n, y: r.minY + n))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY + n))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - n))
        p.addLine(to: CGPoint(x: r.maxX - n, y: r.maxY - n))
        p.addLine(to: CGPoint(x: r.maxX - n, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX + n, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX + n, y: r.maxY - n))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY - n))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + n))
        p.addLine(to: CGPoint(x: r.minX + n, y: r.minY + n))
        p.closeSubpath()
        return p
    }

    func inset(by amount: CGFloat) -> SteppedRectangle {
        var copy = self
        copy.insetAmount += amount
        return copy
    }
}

/// Border solid + hard shadow tanpa blur (DESIGN.md → Elevation & Depth).
/// Ruang untuk shadow ditambahkan ke layout (padding trailing/bottom), jadi tidak terpotong.
private struct PixelFrameModifier: ViewModifier {
    var fill: Color
    var border: CGFloat
    var shadow: CGFloat
    var notch: CGFloat
    var shadowColor: Color

    func body(content: Content) -> some View {
        content
            .background(SteppedRectangle(notch: notch).fill(fill))
            .overlay(SteppedRectangle(notch: notch).strokeBorder(PixelPalette.ink, lineWidth: border))
            .background(
                SteppedRectangle(notch: notch)
                    .fill(shadowColor)
                    .offset(x: shadow, y: shadow)
                    .opacity(shadow > 0 ? 1 : 0)
            )
            .padding(.trailing, shadow)
            .padding(.bottom, shadow)
    }
}

extension View {
    func pixelFrame(
        fill: Color = PixelPalette.panel,
        border: CGFloat = 2,
        shadow: CGFloat = 4,
        notch: CGFloat = 0,
        shadowColor: Color = PixelPalette.ink
    ) -> some View {
        modifier(PixelFrameModifier(fill: fill, border: border, shadow: shadow, notch: notch, shadowColor: shadowColor))
    }

    /// Resting RPG panel: `#FFFDF9`, border 2px, shadow 4px.
    func pixelCard(fill: Color = PixelPalette.panel) -> some View {
        padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .pixelFrame(fill: fill, border: 2, shadow: 4)
    }
}
