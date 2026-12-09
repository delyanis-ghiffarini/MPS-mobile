import SwiftUI

/// Kerangka layar auth: kanvas krem, scroll, lebar maksimum agar rapi juga di layar besar.
struct AuthScaffold<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            PixelPalette.canvas.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) { content() }
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.lg)
                    .frame(maxWidth: 520)
                    .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// Header: peta ilustrasi dalam bingkai laut + judul layar.
struct AuthHero: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            PixelBadge(text: "Rumah Nusantara", fill: PixelPalette.yellow)

            MapLayersView(regions: RegionCatalog.all)
                .padding(Spacing.sm)
                .frame(maxWidth: .infinity)
                .pixelFrame(fill: PixelPalette.sky, border: 3, shadow: 6)

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(title).pixelText(.headlineLgMobile)
                Text(subtitle).pixelText(.bodyMd)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}
