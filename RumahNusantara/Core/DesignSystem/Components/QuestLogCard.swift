import SwiftUI

private struct HorizontalLine: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return p
    }
}

/// Kartu dua-tone: atas putih, bawah kuning hangat, dipisah garis perforasi putus-putus.
struct QuestLogCard<Top: View, Bottom: View>: View {
    @ViewBuilder var top: () -> Top
    @ViewBuilder var bottom: () -> Bottom

    var body: some View {
        VStack(spacing: 0) {
            top()
                .padding(Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(PixelPalette.white)

            HorizontalLine()
                .stroke(PixelPalette.ink, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                .frame(height: 2)

            bottom()
                .padding(Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(PixelPalette.yellow)
        }
        .overlay(Rectangle().strokeBorder(PixelPalette.ink, lineWidth: 2))
        .background(Rectangle().fill(PixelPalette.ink).offset(x: 4, y: 4))
        .padding(.trailing, 4)
        .padding(.bottom, 4)
    }
}
