import SwiftUI

/// Ringkasan pulau terpilih dalam gaya Quest-Log: atas putih (lore), bawah kuning (aksi).
struct RegionQuestCard: View {
    let region: Region
    let onOpen: () -> Void

    var body: some View {
        QuestLogCard {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                PixelBadge(text: "Pulau terpilih", fill: region.fill)
                Text(region.name).pixelText(.headlineMd)
                Text(region.tagline)
                    .pixelText(.bodyMd)
                    .fixedSize(horizontal: false, vertical: true)
                FlowLayout {
                    ForEach(region.highlights, id: \.self) { PixelBadge(text: $0, fill: region.fill) }
                }
            }
        } bottom: {
            Button(action: onOpen) { Text("Lihat wisata & kuliner") }
                .buttonStyle(.pixel(.primary))
        }
    }
}
