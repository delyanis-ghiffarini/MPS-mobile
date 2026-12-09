import SwiftUI
import UIKit

/// Space Mono (heading/HUD) + Nunito Sans (body). Jika berkas font belum dimasukkan ke
/// `Resources/Fonts`, otomatis jatuh ke monospaced / system supaya build tetap jalan.
enum PixelFont {
    private static let monoName = resolve(["SpaceMono-Bold", "SpaceMono-Regular"])
    private static let textName = resolve([
        "NunitoSans-Regular", "NunitoSans10pt-Regular", "NunitoSans_10pt-Regular", "NunitoSans12pt-Regular"
    ])

    private static func resolve(_ candidates: [String]) -> String? {
        candidates.first { UIFont(name: $0, size: 12) != nil }
    }

    static func mono(_ size: CGFloat) -> Font {
        if let monoName { return .custom(monoName, size: size, relativeTo: .body) }
        return .system(size: size, weight: .bold, design: .monospaced)
    }

    static func text(_ size: CGFloat) -> Font {
        if let textName { return .custom(textName, size: size, relativeTo: .body) }
        return .system(size: size, weight: .regular, design: .default)
    }
}

/// Skala tipografi persis seperti token `typography` di DESIGN.md.
enum PixelTextStyle {
    case display, headlineLg, headlineLgMobile, headlineMd, headlineSm
    case bodyLg, bodyMd, bodySm
    case labelLg, labelMd, labelSm, badge

    var size: CGFloat {
        switch self {
        case .display: 34
        case .headlineLg: 28
        case .headlineLgMobile: 22
        case .headlineMd: 20
        case .headlineSm: 16
        case .bodyLg: 17
        case .bodyMd: 15
        case .bodySm: 13
        case .labelLg: 14
        case .labelMd: 12
        case .labelSm: 11
        case .badge: 10
        }
    }

    var lineHeight: CGFloat {
        switch self {
        case .display: 42
        case .headlineLg: 34
        case .headlineLgMobile: 28
        case .headlineMd: 26
        case .headlineSm: 22
        case .bodyLg: 24
        case .bodyMd: 22
        case .bodySm: 18
        case .labelLg: 18
        case .labelMd: 16
        case .labelSm: 14
        case .badge: 12
        }
    }

    var tracking: CGFloat {
        switch self {
        case .display: -0.5
        case .headlineLg: -0.3
        case .headlineLgMobile: -0.2
        case .headlineMd, .headlineSm: 0
        case .bodyLg: -0.2
        case .bodyMd: -0.1
        case .bodySm: 0
        case .labelLg, .labelMd: 0.5
        case .labelSm: 0.6
        case .badge: 0.8
        }
    }

    var isMono: Bool {
        switch self {
        case .bodyLg, .bodyMd, .bodySm: false
        default: true
        }
    }

    /// `label-*` dan `badge-pixel` selalu kapital.
    var isUppercase: Bool {
        switch self {
        case .labelLg, .labelMd, .labelSm, .badge: true
        default: false
        }
    }

    var font: Font { isMono ? PixelFont.mono(size) : PixelFont.text(size) }
}

private struct PixelTextModifier: ViewModifier {
    let style: PixelTextStyle
    let color: Color

    func body(content: Content) -> some View {
        content
            .font(style.font)
            .tracking(style.tracking)
            .lineSpacing(max(0, style.lineHeight - style.size * 1.2))
            .textCase(style.isUppercase ? .uppercase : nil)
            .foregroundStyle(color)
    }
}

extension View {
    /// `Text("Halo").pixelText(.headlineMd)`
    func pixelText(_ style: PixelTextStyle, color: Color = PixelPalette.ink) -> some View {
        modifier(PixelTextModifier(style: style, color: color))
    }
}
