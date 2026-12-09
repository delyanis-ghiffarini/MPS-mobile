import SwiftUI

/// Muncul saat ikon peta disentuh: ringkasan 1 wisata + 1 pilihan kuliner untuk pulau itu.
struct HighlightSheet: View {
    let region: Region
    let highlight: Highlight
    let destination: Destination
    /// Dipanggil saat pengguna ingin membuka halaman detail destinasi.
    let onOpenDestination: () -> Void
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
                        Text(destination.name).pixelText(.headlineMd)
                        Label(destination.location, systemImage: "mappin.and.ellipse")
                            .pixelText(.bodySm, color: PixelPalette.muted)
                        Text(destination.summary)
                            .pixelText(.bodyMd)
                            .fixedSize(horizontal: false, vertical: true)
                        PixelBadge(text: destination.kategori, fill: PixelPalette.sage)
                        Button(action: onOpenDestination) { Text("Lihat detail ekspedisi") }
                            .buttonStyle(.pixel(.primary))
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
