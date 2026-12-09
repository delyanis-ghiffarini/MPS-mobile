import Foundation

/// Destinasi wisata (dibundel di `destinations.json`). Field opsional hanya tampil bila datanya ada.
struct Destination: Codable, Identifiable, Hashable {
    struct Tag: Codable, Hashable { let label: String; let tone: String }
    struct Essential: Codable, Hashable { let primary: String; let secondary: String? }
    struct Essentials: Codable, Hashable {
        let hours: Essential?
        let fee: Essential?
        let idealVisit: Essential?
        let access: Essential?
        var isEmpty: Bool { hours == nil && fee == nil && idealVisit == nil && access == nil }
    }
    struct Coordinate: Codable, Hashable { let lat: Double; let lon: Double }
    struct Nearby: Codable, Hashable { let name: String; let subtitle: String; let distanceKm: Int }

    let id: String
    let regionID: String
    let provinceID: String
    let name: String
    let location: String
    let kategori: String
    let tags: [Tag]
    let summary: String
    let about: String
    let lore: String?
    let elevation: String?
    let imageURL: String?
    let coordinate: Coordinate
    let essentials: Essentials
    /// Nama SF Symbol untuk placeholder foto.
    let symbol: String
    let nearby: [Nearby]

    var isCultural: Bool {
        kategori.localizedCaseInsensitiveContains("budaya") || kategori.localizedCaseInsensitiveContains("sejarah")
    }

    var googleMapsURL: URL? {
        URL(string: "https://www.google.com/maps/search/?api=1&query=\(coordinate.lat),\(coordinate.lon)")
    }
}

enum DestinationCatalog {
    static let all: [Destination] = load()

    static func destination(id: String) -> Destination? { all.first { $0.id == id } }

    static func load(bundle: Bundle = .main) -> [Destination] {
        guard
            let url = bundle.url(forResource: "destinations", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let items = try? JSONDecoder().decode([Destination].self, from: data)
        else { return [] }
        return items
    }
}
