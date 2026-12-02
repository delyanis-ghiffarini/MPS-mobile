import SwiftUI

/// Muncul saat ikon peta disentuh: 1 informasi wisata + 1 pilihan kuliner untuk pulau itu.
struct HighlightSheet: View {
    let region: Region
    let highlight: Highlight
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            PixelPalette.canvas.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    HStack {
                        PixelBadge(text: region.name, fill: region.fill)
                        Spacer()
                        Button { dismiss() } label: { Image(systemName: "xmark").foregroundStyle(PixelPalette.ink).frame(width: 20, height: 20) }
                            .buttonStyle(.pixel(.sky, expands: false))
                            .accessibilityLabel("Tutup")
                    }

                    PixelDialogBox(title: "Wisata", showsCursor: false) {
                        Text(highlight.wisata.name).pixelText(.headlineMd)
                        Label(highlight.wisata.location, systemImage: "mappin.and.ellipse")
                            .pixelText(.bodySm, color: PixelPalette.muted)
                        Text(highlight.wisata.description)
                            .pixelText(.bodyMd)
                            .fixedSize(horizontal: false, vertical: true)
                        PixelBadge(text: highlight.wisata.kategori, fill: PixelPalette.sage)
                    }

                    PixelDialogBox(title: "Kuliner", showsCursor: false) {
                        Text(highlight.kuliner.name).pixelText(.headlineMd)
                        Label("\(highlight.kuliner.daerah), \(highlight.kuliner.provinsi)", systemImage: "fork.knife")
                            .pixelText(.bodySm, color: PixelPalette.muted)
                        Text(highlight.kuliner.description)
                            .pixelText(.bodyMd)
                            .fixedSize(horizontal: false, vertical: true)
                        FlowLayout {
                            PixelBadge(text: highlight.kuliner.kepedasan, fill: PixelPalette.peach)
                            PixelBadge(text: highlight.kuliner.diet, fill: PixelPalette.sage)
                            PixelBadge(text: highlight.kuliner.bahanUtama, fill: PixelPalette.lavender)
                        }
                    }
                }
                .padding(Spacing.md)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
    }
}

#Preview {
    let region = RegionCatalog.all[0]
    if let highlight = HighlightRepository.load()[region.id] {
        HighlightSheet(region: region, highlight: highlight)
    } else {
        Text("highlights.json tidak ditemukan")
    }
}
