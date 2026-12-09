import SwiftUI

/// Kursor `▼` berkedip di pojok kanan bawah dialog.
struct BlinkingCursor: View {
    @State private var visible = true

    var body: some View {
        Text("▼")
            .pixelText(.labelSm)
            .opacity(visible ? 1 : 0)
            .task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .milliseconds(550))
                    visible.toggle()
                }
            }
            .accessibilityHidden(true)
    }
}

/// Dialog RPG: border 3px, hard shadow 6px, sudut bertingkat, tag judul kuning di kiri atas.
struct PixelDialogBox<Content: View>: View {
    let title: String
    var showsCursor = true
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: Spacing.md) { content() }
                .padding(Spacing.md)
                .padding(.top, Spacing.xs)
                .padding(.bottom, showsCursor ? Spacing.xs : 0)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .bottomTrailing) {
                    if showsCursor { BlinkingCursor().padding(Spacing.xs) }
                }
                .pixelFrame(fill: PixelPalette.panel, border: 3, shadow: 6, notch: 4)

            PixelBadge(text: title, fill: PixelPalette.yellow)
                .offset(x: Spacing.sm, y: -12)
        }
        .padding(.top, 12)
    }
}
