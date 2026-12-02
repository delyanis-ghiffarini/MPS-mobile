import CoreText
import Foundation

/// Mendaftarkan semua .ttf/.otf yang ada di bundle saat aplikasi mulai, jadi tidak perlu `UIAppFonts`.
/// Cukup letakkan SpaceMono-Bold.ttf dan NunitoSans-Regular.ttf di `Resources/Fonts/`.
enum FontRegistrar {
    static func registerBundledFonts(bundle: Bundle = .main) {
        for ext in ["ttf", "otf"] {
            for url in bundle.urls(forResourcesWithExtension: ext, subdirectory: nil) ?? [] {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }
}
