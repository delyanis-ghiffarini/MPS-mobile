import Foundation

/// Satu pilihan kuliner untuk sebuah pulau + rujukan ke destinasi unggulannya (`highlights.json`).
/// Informasi wisatanya sendiri ada di `Destination`.
struct Highlight: Codable, Identifiable, Equatable {
    var id: String { regionID }
    let regionID: String        // sama dengan Region.id / id grup SVG
    let destinationID: String   // → Destination.id (ikon peta diletakkan di provinsinya)
    let kuliner: Kuliner

    struct Kuliner: Codable, Equatable {
        let name: String
        let daerah: String
        let provinsi: String
        let bahanUtama: String
        let kepedasan: String
        let diet: String
        let description: String
    }

    var destination: Destination? { DestinationCatalog.destination(id: destinationID) }
}

enum HighlightRepository {
    /// Memuat `highlights.json` dari bundle; kunci = regionID.
    static func load(bundle: Bundle = .main) -> [String: Highlight] {
        guard
            let url = bundle.url(forResource: "highlights", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let items = try? JSONDecoder().decode([Highlight].self, from: data)
        else { return [:] }
        return Dictionary(uniqueKeysWithValues: items.map { ($0.regionID, $0) })
    }
}
