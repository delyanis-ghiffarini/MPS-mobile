import SwiftUI

/// Peta statis (tanpa gesture). Dipakai sebagai ilustrasi di Login/Register dan sebagai isi `InteractiveMapView`.
/// Saat sebuah pulau terpilih, provinsinya digambar di dalam pulau itu beserta label dan ikon wisata.
struct MapLayersView: View {
    let regions: [Region]
    var selectedID: Region.ID? = nil
    var markerProvinceID: String? = nil
    /// Skala zoom saat ini; dipakai agar label/ikon/garis tetap berukuran nyaman di layar.
    var zoom: CGFloat = 1

    var body: some View {
        ZStack {
            ForEach(regions) { region in
                if region.id != selectedID {
                    RegionLayer(region: region, isLifted: false, isDimmed: selectedID != nil, zoom: zoom)
                }
            }
            // Pulau terpilih digambar terakhir: terangkat + hard shadow piksel + provinsi.
            if let selected = regions.first(where: { $0.id == selectedID }) {
                RegionLayer(region: selected, isLifted: true, isDimmed: false, zoom: zoom)
            }
        }
        .aspectRatio(MapGeometry.aspectRatio, contentMode: .fit)
        .overlay {
            if let selectedID {
                ProvinceLabels(regionID: selectedID, markerID: markerProvinceID, zoom: zoom)
            }
        }
        .accessibilityHidden(true)
    }
}

private struct RegionLayer: View {
    let region: Region
    let isLifted: Bool
    let isDimmed: Bool
    let zoom: CGFloat

    var body: some View {
        if let geometry = MapGeometry.geometry(for: region.id) {
            ZStack {
                if isLifted {
                    RegionShape(source: geometry.main)
                        .fill(PixelPalette.ink)
                        .offset(x: 5, y: 5)
                }
                RegionShape(source: geometry.main).fill(region.fill)
                if isLifted { provinceCells(clippedTo: geometry.main) }
                if let light = geometry.light {
                    RegionShape(source: light).fill(PixelPalette.white.opacity(0.55))
                }
                if let dark = geometry.dark {
                    RegionShape(source: dark).fill(PixelPalette.ink.opacity(0.4))
                }
                RegionShape(source: geometry.main)
                    .stroke(PixelPalette.ink, lineWidth: isLifted ? 3 : 2)
            }
            .opacity(isDimmed ? 0.6 : 1)
        }
    }

    /// Sel provinsi berselang-seling terang, dengan garis batas putus-putus, dipotong mengikuti bentuk pulau.
    private func provinceCells(clippedTo island: Path) -> some View {
        let provinces = MapGeometry.provinces(for: region.id)
        return ZStack {
            ForEach(Array(provinces.enumerated()), id: \.element.id) { index, province in
                RegionShape(source: province.cell)
                    .fill(PixelPalette.white.opacity(index.isMultiple(of: 2) ? 0.0 : 0.38))
                RegionShape(source: province.cell)
                    .stroke(PixelPalette.ink.opacity(0.75), style: StrokeStyle(lineWidth: 1.6 / max(zoom, 1), dash: [5 / max(zoom, 1), 3 / max(zoom, 1)]))
            }
        }
        .clipShape(RegionShape(source: island))
    }
}

/// Nama provinsi + satu ikon pin di provinsi yang memuat wisata & kuliner pilihan.
private struct ProvinceLabels: View {
    let regionID: String
    let markerID: String?
    let zoom: CGFloat

    private func u(_ v: CGFloat) -> CGFloat { v / max(zoom, 1) }

    var body: some View {
        GeometryReader { proxy in
            ForEach(MapGeometry.provinces(for: regionID)) { province in
                let point = MapGeometry.point(forViewBox: province.anchor, in: proxy.size)
                let isMarker = province.id == markerID

                Text(province.name)
                    .font(PixelFont.mono(u(8.5)))
                    .textCase(.uppercase)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(PixelPalette.ink)
                    .padding(.horizontal, u(3))
                    .padding(.vertical, u(1.5))
                    .frame(maxWidth: u(86))
                    .background(isMarker ? PixelPalette.yellow : PixelPalette.panel.opacity(0.9))
                    .overlay(Rectangle().strokeBorder(PixelPalette.ink, lineWidth: u(1)))
                    .position(x: point.x, y: point.y + (isMarker ? u(20) : 0))

                if isMarker {
                    ZStack {
                        Rectangle().fill(PixelPalette.ink).offset(x: u(2), y: u(2))
                        Rectangle().fill(PixelPalette.yellow)
                        Rectangle().strokeBorder(PixelPalette.ink, lineWidth: u(2))
                        Image(systemName: "mappin")
                            .font(.system(size: u(13), weight: .bold))
                            .foregroundStyle(PixelPalette.ink)
                    }
                    .frame(width: u(24), height: u(24))
                    .position(x: point.x, y: point.y - u(4))
                }
            }
        }
    }
}

#Preview {
    MapLayersView(regions: RegionCatalog.all, selectedID: "sumatera", markerProvinceID: "jambi", zoom: 1)
        .padding()
        .background(PixelPalette.sky)
}
