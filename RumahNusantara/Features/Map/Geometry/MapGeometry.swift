import SwiftUI

/// Path SwiftUI sebuah wilayah (ruang koordinat viewBox SVG).
final class RegionGeometry {
    let main: Path
    let dark: Path?
    let light: Path?

    /// Area sentuh yang lebih toleran (outline dipertebal) supaya pulau kecil
    /// seperti Bali & Maluku tetap mudah ditekan. Dihitung malas saat pertama dibutuhkan.
    private(set) lazy var tapArea: Path = main.strokedPath(
        StrokeStyle(lineWidth: 36, lineCap: .round, lineJoin: .round)
    )

    init(layers: IndonesiaMapData.Layers) {
        main = SVGPathParser.path(from: layers.main)
        dark = layers.dark.map(SVGPathParser.path(from:))
        light = layers.light.map(SVGPathParser.path(from:))
    }
}

/// Provinsi ilustratif di dalam sebuah pulau (sel Voronoi, dipotong oleh bentuk pulau saat digambar).
struct ProvinceGeometry: Identifiable {
    let id: String
    let name: String
    let cell: Path
    let anchor: CGPoint     // koordinat viewBox
}

enum MapGeometry {
    static let contentRect = IndonesiaMapData.contentRect
    static var aspectRatio: CGFloat { contentRect.width / contentRect.height }

    private static let all: [String: RegionGeometry] = IndonesiaMapData.layers.mapValues(RegionGeometry.init(layers:))

    private static let provinceTable: [String: [ProvinceGeometry]] = IndonesiaProvinceData.byRegion.mapValues { list in
        list.map { ProvinceGeometry(id: $0.id, name: $0.name, cell: SVGPathParser.path(from: $0.cell), anchor: $0.anchor) }
    }

    static func geometry(for regionID: String) -> RegionGeometry? { all[regionID] }

    static func provinces(for regionID: String) -> [ProvinceGeometry] { provinceTable[regionID] ?? [] }

    /// Koordinat viewBox → koordinat pada peta yang tampil berukuran `size`.
    static func point(forViewBox p: CGPoint, in size: CGSize) -> CGPoint {
        CGPoint(
            x: (p.x - contentRect.minX) / contentRect.width * size.width,
            y: (p.y - contentRect.minY) / contentRect.height * size.height
        )
    }

    /// Titik satuan (0...1 pada kotak peta yang tampil) → koordinat viewBox SVG.
    static func viewBoxPoint(fromUnit unit: CGPoint) -> CGPoint {
        CGPoint(
            x: contentRect.minX + unit.x * contentRect.width,
            y: contentRect.minY + unit.y * contentRect.height
        )
    }

    /// Wilayah yang tersentuh: cocokkan bentuk persis dulu, baru area toleran.
    static func regionID(at point: CGPoint, among ids: [String]) -> String? {
        for id in ids where all[id]?.main.contains(point) == true { return id }
        for id in ids where all[id]?.tapArea.contains(point) == true { return id }
        return nil
    }
}
