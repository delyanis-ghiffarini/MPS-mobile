import SwiftUI

/// Satu wilayah budaya. `id` sama dengan id grup di SVG peta.
struct Region: Identifiable, Hashable {
    let id: String
    let name: String
    let tagline: String
    let highlights: [String]
    let fill: Color

    static func == (lhs: Region, rhs: Region) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
