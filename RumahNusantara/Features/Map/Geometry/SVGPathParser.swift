import SwiftUI

/// Parser minimal untuk data path hasil `generate_map_data.py`:
/// hanya perintah absolut M, L, C, Z, dipisah spasi (mis. "M 10 20 C 1 2 3 4 5 6 Z").
enum SVGPathParser {
    static func path(from data: String) -> Path {
        var path = Path()
        let tokens = data.split(separator: " ")
        var command: Character = "M"
        var i = 0

        func value(_ offset: Int) -> CGFloat {
            guard i + offset < tokens.count else { return 0 }
            return CGFloat(Double(tokens[i + offset]) ?? 0)
        }
        func point(_ offset: Int) -> CGPoint { CGPoint(x: value(offset), y: value(offset + 1)) }

        while i < tokens.count {
            if let first = tokens[i].first, first.isLetter {
                command = first
                i += 1
                if command == "Z" { path.closeSubpath() }
                continue
            }
            switch command {
            case "M":
                path.move(to: point(0))
                i += 2
                command = "L"            // pasangan berikutnya setelah M dianggap L
            case "L":
                path.addLine(to: point(0))
                i += 2
            case "C":
                path.addCurve(to: point(4), control1: point(0), control2: point(2))
                i += 6
            default:
                i += 1
            }
        }
        return path
    }
}
