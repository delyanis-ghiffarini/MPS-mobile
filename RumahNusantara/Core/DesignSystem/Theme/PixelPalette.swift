import SwiftUI

/// Palet "Nusantara Wanderer" (DESIGN.md). Semua container pastel dipasangkan dengan `ink`.
enum PixelPalette {
    // Kanvas & permukaan
    static let canvas  = Color(hex: 0xF8F4EA)   // perkamen hangat
    static let panel   = Color(hex: 0xFFFDF9)   // dialog, kartu quest
    static let white   = Color(hex: 0xFFFFFF)

    // Tinta & garis
    static let ink     = Color(hex: 0x55483E)   // teks utama, border, hard shadow
    static let muted   = Color(hex: 0x8A7B70)   // metadata, placeholder, state terkunci
    static let divider = Color(hex: 0xD8CEBE)
    static let bevel   = Color(hex: 0xDDDAD0)   // inset bevel input

    // Aksen biome / HUD
    static let sage     = Color(hex: 0xC7D8B5)  // dataran tinggi, XP selesai
    static let sky      = Color(hex: 0xC9DDF2)  // pesisir, tombol sekunder, laut
    static let peach    = Color(hex: 0xF2CBB8)  // warisan, quest unggulan
    static let lavender = Color(hex: 0xDDD1EA)  // festival malam, kuliner
    static let yellow   = Color(hex: 0xF3E3A6)  // koin, bintang, badge aktif

    // Turunan dari token DESIGN.md (dipakai untuk wilayah ke-5 s.d. ke-7 di peta)
    static let sageDim  = Color(hex: 0xBBCCAA)  // secondary-fixed-dim
    static let taupe    = Color(hex: 0xD6C3B6)  // primary-fixed-dim

    // Status
    static let error          = Color(hex: 0xBA1A1A)
    static let errorContainer = Color(hex: 0xFFDAD6)
}

extension PixelPalette {
    /// Nama nada di JSON (`"sage"`, `"peach"`, …) → warna palet.
    static func tone(named name: String) -> Color {
        switch name {
        case "sage": sage
        case "sky": sky
        case "peach": peach
        case "lavender": lavender
        case "yellow": yellow
        default: panel
        }
    }
}
