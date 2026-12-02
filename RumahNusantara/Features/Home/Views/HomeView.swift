import SwiftUI

/// Beranda / Explore: peta Indonesia → sentuh pulau (zoom ke provinsi) → sentuh ikon → wisata & kuliner.
struct HomeView: View {
    @Environment(SessionStore.self) private var session

    @State private var selectedID: Region.ID?
    @State private var explored: Set<Region.ID> = []     // sementara per sesi; persist via UserDefaults di tahap berikutnya
    @State private var isShowingDetail = false
    @State private var isConfirmingLogout = false
    @State private var highlights = HighlightRepository.load()

    private let regions = RegionCatalog.all

    private var selectedRegion: Region? { regions.first { $0.id == selectedID } }
    private var selectedHighlight: Highlight? { selectedID.flatMap { highlights[$0] } }

    var body: some View {
        ZStack {
            PixelPalette.canvas.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    header
                    guideDialog
                    mapPanel
                    regionChips
                    detailSection
                    progressSection
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.lg)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
        .confirmationDialog("Keluar dari akun?", isPresented: $isConfirmingLogout, titleVisibility: .visible) {
            Button("Keluar", role: .destructive) { session.logout() }
            Button("Batal", role: .cancel) {}
        }
        .sheet(isPresented: $isShowingDetail) {
            if let region = selectedRegion, let highlight = selectedHighlight {
                HighlightSheet(region: region, highlight: highlight)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationBackground(PixelPalette.canvas)
            }
        }
    }

    // MARK: Bagian layar

    private var header: some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("Jelajahi Nusantara").pixelText(.labelSm, color: PixelPalette.muted)
                Text("Halo, \(session.currentUser?.firstName ?? "Wanderer")!")
                    .pixelText(.headlineMd)
                    .lineLimit(2)
                PixelBadge(text: "LV.\(explored.count + 1) Wanderer", fill: PixelPalette.yellow)
                    .padding(.top, Spacing.xxs)
            }
            Spacer(minLength: Spacing.sm)
            Button { isConfirmingLogout = true } label: {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .foregroundStyle(PixelPalette.ink)
                    .frame(width: 20, height: 20)
            }
            .buttonStyle(.pixel(.sky, expands: false))
            .accessibilityLabel("Keluar")
        }
    }

    private var guideDialog: some View {
        PixelDialogBox(title: "Pemandu") {
            Text(selectedRegion == nil
                 ? "Sentuh sebuah pulau untuk melihat provinsinya. Cubit untuk memperbesar peta."
                 : "Sentuh ikon pin kuning untuk melihat wisata dan kuliner pilihan di \(selectedRegion?.name ?? "").")
                .pixelText(.bodyMd)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var mapPanel: some View {
        InteractiveMapView(
            regions: regions,
            selectedID: selectedID,
            markerProvinceID: selectedHighlight?.provinceID,
            onSelect: select,
            onMarkerTap: { if selectedHighlight != nil { isShowingDetail = true } }
        )
        .padding(Spacing.xs)
        .overlay(alignment: .topLeading) {
            if selectedID != nil {
                Button { select(nil) } label: { Label("Semua pulau", systemImage: "chevron.left") }
                    .buttonStyle(.pixel(.yellow, expands: false))
                    .scaleEffect(0.8, anchor: .topLeading)
                    .padding(Spacing.xs)
                    .transition(.opacity)
            }
        }
        .pixelFrame(fill: PixelPalette.sky, border: 3, shadow: 6)
    }

    private var regionChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.xs) {
                ForEach(regions) { region in
                    PixelChip(title: region.name, fill: region.fill, isSelected: region.id == selectedID) {
                        select(region.id)
                    }
                }
            }
            .padding(.vertical, Spacing.xxs)
        }
    }

    @ViewBuilder
    private var detailSection: some View {
        if let region = selectedRegion {
            RegionQuestCard(region: region) { isShowingDetail = selectedHighlight != nil }
        } else {
            Text("Belum ada pulau dipilih. Sentuh pulau di peta atau pilih dari daftar di atas.")
                .pixelText(.bodyMd, color: PixelPalette.muted)
                .pixelCard()
        }
    }

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Jejak penjelajah").pixelText(.labelMd)
            PixelProgressBar(value: explored.count, total: regions.count, fill: PixelPalette.sage)
            Text("\(explored.count) dari \(regions.count) pulau dibuka")
                .pixelText(.bodySm, color: PixelPalette.muted)
        }
        .pixelCard()
    }

    // MARK: Aksi

    private func select(_ id: Region.ID?) {
        withAnimation(.linear(duration: 0.12)) { selectedID = id }
        if let id { explored.insert(id) }
    }
}

#Preview {
    HomeView().environment(SessionStore.preview(loggedIn: true))
}
