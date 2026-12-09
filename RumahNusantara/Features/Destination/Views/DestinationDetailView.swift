import SwiftUI

/// Detail sebuah destinasi. Aksi sesuai flowchart: Lihat Google Maps · Simpan bookmark.
struct DestinationDetailView: View {
    let destination: Destination

    @Environment(BookmarkStore.self) private var bookmarks
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    private var region: Region? { RegionCatalog.all.first { $0.id == destination.regionID } }
    private var tint: Color { region?.fill ?? PixelPalette.sage }
    private var isBookmarked: Bool { bookmarks.isBookmarked(destination.id) }

    var body: some View {
        ZStack {
            PixelPalette.canvas.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    topBar
                    hero
                    titleBlock
                    if !destination.essentials.isEmpty { essentials }
                    about
                    if !destination.nearby.isEmpty { nearby }
                }
                .padding(.horizontal, Spacing.md)
                .padding(.top, Spacing.sm)
                .padding(.bottom, Spacing.lg)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { actionBar }
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: Bagian layar

    private var topBar: some View {
        ZStack {
            Text("Detail Destinasi").pixelText(.labelLg)
            HStack {
                Button { dismiss() } label: { Image(systemName: "chevron.left").foregroundStyle(PixelPalette.ink).frame(width: 20, height: 20) }
                    .buttonStyle(.pixel(.sky, expands: false))
                    .accessibilityLabel("Kembali")
                Spacer()
            }
        }
    }

    private var hero: some View {
        DestinationImage(destination: destination, fill: tint)
            .frame(height: 240)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .topTrailing) {
                Button { bookmarks.toggle(destination.id) } label: {
                    Image(systemName: isBookmarked ? "heart.fill" : "heart")
                        .foregroundStyle(PixelPalette.ink)
                        .frame(width: 20, height: 20)
                }
                .buttonStyle(.pixel(.peach, expands: false))
                .accessibilityLabel(isBookmarked ? "Hapus bookmark" : "Simpan bookmark")
                .padding(Spacing.xs)
            }
            .overlay(alignment: .bottomLeading) {
                PixelBadge(text: region?.name ?? "", fill: PixelPalette.panel).padding(Spacing.sm)
            }
            .pixelFrame(fill: tint, border: 3, shadow: 6)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(destination.name).pixelText(.headlineLgMobile)
            Label(destination.location, systemImage: "mappin.and.ellipse")
                .pixelText(.bodyMd)
            FlowLayout {
                ForEach(destination.tags, id: \.label) { PixelBadge(text: $0.label, fill: PixelPalette.tone(named: $0.tone)) }
            }
        }
    }

    private var essentials: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Info penting").pixelText(.headlineSm)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Spacing.sm), GridItem(.flexible(), spacing: Spacing.sm)], spacing: Spacing.sm) {
                if let e = destination.essentials.hours { EssentialTile(symbol: "clock", title: "Jam buka", item: e) }
                if let e = destination.essentials.fee { EssentialTile(symbol: "ticket", title: "Tiket masuk", item: e) }
                if let e = destination.essentials.idealVisit { EssentialTile(symbol: "sun.max", title: "Waktu terbaik", item: e) }
                if let e = destination.essentials.access { EssentialTile(symbol: "car", title: "Akses", item: e) }
            }
            Text("Harga dan jam dapat berubah. Cek ulang sebelum berangkat.")
                .pixelText(.bodySm, color: PixelPalette.muted)
        }
    }

    private var about: some View {
        PixelDialogBox(title: "Cerita", showsCursor: false) {
            Text("Tentang \(destination.name)").pixelText(.headlineSm)
            Text(destination.about)
                .pixelText(.bodyMd)
                .fixedSize(horizontal: false, vertical: true)
            if let lore = destination.lore {
                HStack(alignment: .top, spacing: Spacing.sm) {
                    Image(systemName: "drop").foregroundStyle(PixelPalette.ink)
                    Text(lore).pixelText(.bodySm).fixedSize(horizontal: false, vertical: true)
                }
                .padding(Spacing.sm)
                .frame(maxWidth: .infinity, alignment: .leading)
                .pixelFrame(fill: PixelPalette.sage, border: 2, shadow: 0)
            }
        }
    }

    private var nearby: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack {
                Text("Lanjutkan perjalananmu").pixelText(.headlineSm)
                Spacer()
                Text("\(destination.nearby.count) pemberhentian").pixelText(.labelSm, color: PixelPalette.muted)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    ForEach(destination.nearby, id: \.name) { stop in
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            ZStack(alignment: .topLeading) {
                                tint.opacity(0.8)
                                Image(systemName: "leaf").font(.system(size: 30, weight: .bold)).foregroundStyle(PixelPalette.ink.opacity(0.35))
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                PixelBadge(text: "\(stop.distanceKm) km", fill: PixelPalette.panel).padding(Spacing.xs)
                            }
                            .frame(height: 90)
                            .overlay(Rectangle().strokeBorder(PixelPalette.ink, lineWidth: 2))
                            Text(stop.name).pixelText(.headlineSm)
                            Text(stop.subtitle).pixelText(.bodySm, color: PixelPalette.muted)
                        }
                        .pixelCard()
                        .frame(width: 230)
                    }
                }
                .padding(.trailing, Spacing.xs)
            }
        }
    }

    private var actionBar: some View {
        HStack(spacing: Spacing.sm) {
            Button {
                if let url = destination.googleMapsURL { openURL(url) }
            } label: { Label("Google Maps", systemImage: "map") }
                .buttonStyle(.pixel(.sky, expands: false))

            Button { bookmarks.toggle(destination.id) } label: {
                Label(isBookmarked ? "Tersimpan" : "Simpan bookmark", systemImage: isBookmarked ? "heart.fill" : "heart")
            }
            .buttonStyle(.pixel(isBookmarked ? .peach : .primary))
        }
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.sm)
        .padding(.bottom, Spacing.xs)
        .background(PixelPalette.canvas)
        .overlay(alignment: .top) { Rectangle().fill(PixelPalette.ink).frame(height: 2) }
    }
}

private struct EssentialTile: View {
    let symbol: String
    let title: String
    let item: Destination.Essential

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Label(title, systemImage: symbol).pixelText(.labelSm)
            Text(item.primary).pixelText(.headlineSm).fixedSize(horizontal: false, vertical: true)
            if let secondary = item.secondary {
                Text(secondary).pixelText(.bodySm, color: PixelPalette.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
        .pixelCard()
    }
}
