import SwiftUI

/// Konten MVP, 7 wilayah. Tahap berikutnya dipindah ke JSON yang dibundel + `Codable` (lihat rencana teknologi).
enum RegionCatalog {
    static let all: [Region] = [
        Region(
            id: "sumatera",
            name: "Sumatera",
            tagline: "Dari rumah gadang Minangkabau sampai tenun songket yang ditenun turun-temurun.",
            highlights: ["Songket", "Rumah Gadang", "Danau Toba"],
            fill: PixelPalette.yellow
        ),
        Region(
            id: "jawa",
            name: "Jawa",
            tagline: "Batik, gamelan, dan wayang yang hidup di desa-desa jauh dari keramaian kota.",
            highlights: ["Batik", "Gamelan", "Wayang"],
            fill: PixelPalette.peach
        ),
        Region(
            id: "kalimantan",
            name: "Kalimantan",
            tagline: "Rumah panjang Dayak, anyaman rotan, dan sungai-sungai di jantung hutan hujan.",
            highlights: ["Rumah Betang", "Anyaman Rotan", "Manik Dayak"],
            fill: PixelPalette.sage
        ),
        Region(
            id: "sulawesi",
            name: "Sulawesi",
            tagline: "Tongkonan Toraja dan perahu pinisi buatan perajin Bugis-Makassar.",
            highlights: ["Tongkonan", "Pinisi", "Kopi Toraja"],
            fill: PixelPalette.lavender
        ),
        Region(
            id: "bali-nusa-tenggara",
            name: "Bali & Nusa Tenggara",
            tagline: "Ritual Bali, tenun ikat Sumba, dan pulau-pulau timur yang masih sunyi.",
            highlights: ["Tenun Ikat", "Ukir Bali", "Pasola"],
            fill: PixelPalette.taupe
        ),
        Region(
            id: "maluku",
            name: "Maluku",
            tagline: "Pulau rempah: pala dan cengkih yang dulu memantik jalur dagang dunia.",
            highlights: ["Pala", "Cengkih", "Tifa"],
            fill: PixelPalette.sageDim
        ),
        Region(
            id: "papua",
            name: "Papua",
            tagline: "Noken, ukiran Asmat, dan tradisi pegunungan serta pesisir yang beragam.",
            highlights: ["Noken", "Ukiran Asmat", "Honai"],
            fill: PixelPalette.panel
        )
    ]
}
