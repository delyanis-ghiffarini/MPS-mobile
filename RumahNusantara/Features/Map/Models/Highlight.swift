import Foundation

/// Satu informasi wisata + satu pilihan kuliner untuk sebuah pulau (dibundel di `highlights.json`).
struct Highlight: Codable, Identifiable, Equatable {
    var id: String { regionID }
    let regionID: String      // sama dengan Region.id / id grup SVG
    let provinceID: String    // provinsi tempat ikon peta diletakkan
    let wisata: Wisata
    let kuliner: Kuliner

    struct Wisata: Codable, Equatable {
        let name: String
        let location: String
        let kategori: String
        let description: String
    }

    struct Kuliner: Codable, Equatable {
        let name: String
        let daerah: String
        let provinsi: String
        let bahanUtama: String
        let kepedasan: String
        let diet: String
        let description: String
    }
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
