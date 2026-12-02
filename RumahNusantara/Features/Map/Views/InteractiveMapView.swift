import SwiftUI

/// Peta dua tingkat: (1) seluruh Indonesia, (2) setelah sebuah pulau dipilih, kamera zoom ke pulau itu
/// dan provinsinya terlihat beserta satu ikon wisata/kuliner yang bisa disentuh.
/// Gesture dipasang pada kontainer tetap; transformasi dibalik manual untuk mendapat titik sentuh di ruang SVG.
struct InteractiveMapView: View {
    let regions: [Region]
    let selectedID: Region.ID?
    var markerProvinceID: String? = nil
    let onSelect: (Region.ID?) -> Void
    var onMarkerTap: () -> Void = {}

    private let zoomRange: ClosedRange<CGFloat> = 1...6
    /// Tinggi kontainer (terhadap lebar) saat sebuah pulau difokuskan — lebih tinggi agar pulau bisa memenuhi bingkai.
    private static let focusedHeightRatio: CGFloat = 0.95

    @State private var scale: CGFloat = 1
    @State private var committedScale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var committedOffset: CGSize = .zero

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let mapSize = CGSize(width: size.width, height: size.width / MapGeometry.aspectRatio)
            ZStack {
                MapLayersView(regions: regions, selectedID: selectedID, markerProvinceID: markerProvinceID, zoom: scale)
                    .frame(width: mapSize.width, height: mapSize.height)
                    .scaleEffect(scale)
                    .offset(offset)
            }
            .frame(width: size.width, height: size.height)
            .clipped()
            .contentShape(Rectangle())
            .gesture(SpatialTapGesture().onEnded { handleTap(at: $0.location, in: size, mapSize: mapSize) })
            .simultaneousGesture(panGesture(in: size), including: scale > 1 ? .all : .none)
            .simultaneousGesture(zoomGesture(in: size))
            .overlay(alignment: .bottomTrailing) { resetButton }
            .onChange(of: selectedID) { _, _ in focus(width: size.width) }
        }
        .aspectRatio(selectedID == nil ? MapGeometry.aspectRatio : 1 / Self.focusedHeightRatio, contentMode: .fit)
        .animation(.easeInOut(duration: 0.45), value: selectedID)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Peta Indonesia. Pilih pulau lewat daftar di bawah peta.")
    }

    // MARK: Kamera

    private func focus(width: CGFloat) {
        let mapSize = CGSize(width: width, height: width / MapGeometry.aspectRatio)
        let containerHeight = width * Self.focusedHeightRatio
        guard let id = selectedID, let bounds = MapGeometry.geometry(for: id)?.main.boundingRect else {
            move(scale: 1, offset: .zero)
            return
        }
        let c = MapGeometry.contentRect
        let originY = (containerHeight - mapSize.height) / 2
        let rect = CGRect(
            x: (bounds.minX - c.minX) / c.width * mapSize.width,
            y: (bounds.minY - c.minY) / c.height * mapSize.height + originY,
            width: bounds.width / c.width * mapSize.width,
            height: bounds.height / c.height * mapSize.height
        )
        let target = (min(width / rect.width, containerHeight / rect.height) * 0.8).clamped(to: zoomRange)
        let center = CGPoint(x: width / 2, y: containerHeight / 2)
        move(
            scale: target,
            offset: CGSize(width: -(rect.midX - center.x) * target, height: -(rect.midY - center.y) * target)
        )
    }

    private func move(scale newScale: CGFloat, offset newOffset: CGSize) {
        withAnimation(.easeInOut(duration: 0.45)) {
            scale = newScale; committedScale = newScale
            offset = newOffset; committedOffset = newOffset
        }
    }

    // MARK: Gesture

    private func zoomGesture(in size: CGSize) -> some Gesture {
        MagnifyGesture()
            .onChanged { value in
                scale = (committedScale * value.magnification).clamped(to: zoomRange)
                offset = clamp(offset, in: size)
            }
            .onEnded { _ in
                committedScale = scale
                committedOffset = offset
            }
    }

    private func panGesture(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { value in
                offset = clamp(
                    CGSize(
                        width: committedOffset.width + value.translation.width,
                        height: committedOffset.height + value.translation.height
                    ),
                    in: size
                )
            }
            .onEnded { _ in committedOffset = offset }
    }

    private func clamp(_ proposed: CGSize, in size: CGSize) -> CGSize {
        let maxX = size.width * scale / 2
        let maxY = size.height * scale / 2
        return CGSize(
            width: proposed.width.clamped(to: -maxX...maxX),
            height: proposed.height.clamped(to: -maxY...maxY)
        )
    }

    // MARK: Hit test

    private func handleTap(at location: CGPoint, in size: CGSize, mapSize: CGSize) {
        // Balik transformasi: layar = pusat + (lokal − pusat) × skala + offset
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let local = CGPoint(
            x: center.x + (location.x - center.x - offset.width) / scale,
            y: center.y + (location.y - center.y - offset.height) / scale
        )
        let origin = CGPoint(x: (size.width - mapSize.width) / 2, y: (size.height - mapSize.height) / 2)

        // 1) ikon wisata/kuliner (jika ada)
        if let id = selectedID, let markerID = markerProvinceID,
           let province = MapGeometry.provinces(for: id).first(where: { $0.id == markerID }) {
            let p = MapGeometry.point(forViewBox: province.anchor, in: mapSize)
            let marker = CGPoint(x: p.x + origin.x, y: p.y + origin.y - 4 / scale)
            if hypot(local.x - marker.x, local.y - marker.y) < 26 / scale {
                onMarkerTap()
                return
            }
        }

        // 2) pulau
        let unit = CGPoint(x: (local.x - origin.x) / mapSize.width, y: (local.y - origin.y) / mapSize.height)
        onSelect(MapGeometry.regionID(at: MapGeometry.viewBoxPoint(fromUnit: unit), among: regions.map(\.id)))
    }

    // MARK: Tombol reset zoom

    @ViewBuilder
    private var resetButton: some View {
        if scale > 1.01 {
            Button { move(scale: 1, offset: .zero) } label: {
                Image(systemName: "arrow.up.left.and.down.right.magnifyingglass")
                    .foregroundStyle(PixelPalette.ink)
                    .frame(width: 20, height: 20)
            }
            .buttonStyle(.pixel(.yellow, expands: false))
            .scaleEffect(0.8, anchor: .bottomTrailing)
            .accessibilityLabel("Kembalikan zoom peta")
            .padding(Spacing.xxs)
        }
    }
}
