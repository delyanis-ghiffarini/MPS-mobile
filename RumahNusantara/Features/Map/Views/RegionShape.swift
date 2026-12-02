import SwiftUI

/// Skala path (koordinat viewBox) ke kotak tampilan; tetap vektor sehingga tajam saat di-zoom.
struct RegionShape: Shape {
    let source: Path

    func path(in rect: CGRect) -> Path {
        let c = MapGeometry.contentRect
        let sx = rect.width / c.width
        let sy = rect.height / c.height
        let transform = CGAffineTransform(translationX: rect.minX - c.minX * sx, y: rect.minY - c.minY * sy)
            .scaledBy(x: sx, y: sy)
        return source.applying(transform)
    }
}
