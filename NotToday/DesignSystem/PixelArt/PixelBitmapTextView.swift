import SwiftUI

/// Renders authentic, razor-sharp 8-bit Silkscreen-style blocky pixel lettering
/// on a SwiftUI `Canvas` so splash wordmarks and speech bubbles render with true
/// pixel-art geometry on every device without requiring external font binaries.
struct PixelBitmapTextView: View {
    let text: String
    var pixelSize: CGFloat = 2.4
    var letterSpacingPixels: Int = 2
    var color: Color

    // 7-row chunky bold pixel glyphs matching Silkscreen Bold proportions
    private static let glyphs: [Character: [String]] = [
        "A": [
            ".XXXX.",
            "XX..XX",
            "XX..XX",
            "XXXXXX",
            "XX..XX",
            "XX..XX",
            "XX..XX"
        ],
        "B": [
            "XXXXX.",
            "XX..XX",
            "XX..XX",
            "XXXXX.",
            "XX..XX",
            "XX..XX",
            "XXXXX."
        ],
        "D": [
            "XXXXX.",
            "XX..XX",
            "XX..XX",
            "XX..XX",
            "XX..XX",
            "XX..XX",
            "XXXXX."
        ],
        "E": [
            "XXXXXX",
            "XX....",
            "XX....",
            "XXXXX.",
            "XX....",
            "XX....",
            "XXXXXX"
        ],
        "M": [
            "XX...XX",
            "XXX.XXX",
            "XXXXXXX",
            "XX.X.XX",
            "XX...XX",
            "XX...XX",
            "XX...XX"
        ],
        "N": [
            "XX...XX",
            "XXX..XX",
            "XXXX.XX",
            "XX.XXXX",
            "XX..XXX",
            "XX...XX",
            "XX...XX"
        ],
        "O": [
            ".XXXX.",
            "XX..XX",
            "XX..XX",
            "XX..XX",
            "XX..XX",
            "XX..XX",
            ".XXXX."
        ],
        "T": [
            "XXXXXX",
            "..XX..",
            "..XX..",
            "..XX..",
            "..XX..",
            "..XX..",
            "..XX.."
        ],
        "Y": [
            "XX..XX",
            "XX..XX",
            ".XXXX.",
            "..XX..",
            "..XX..",
            "..XX..",
            "..XX.."
        ],
        "?": [
            ".XXXX.",
            "XX..XX",
            "...XX.",
            "..XX..",
            "..XX..",
            "......",
            "..XX.."
        ],
        "!": [
            "XX",
            "XX",
            "XX",
            "XX",
            "XX",
            "..",
            "XX"
        ],
        " ": [
            "...",
            "...",
            "...",
            "...",
            "...",
            "...",
            "..."
        ]
    ]

    private var uppercasedChars: [Character] {
        Array(text.uppercased())
    }

    private var totalPixelWidth: Int {
        guard !uppercasedChars.isEmpty else { return 0 }
        var sum = 0
        for (idx, ch) in uppercasedChars.enumerated() {
            let rows = Self.glyphs[ch] ?? Self.glyphs[" "]!
            sum += rows.first?.count ?? 3
            if idx < uppercasedChars.count - 1 {
                sum += letterSpacingPixels
            }
        }
        return sum
    }

    var body: some View {
        let width = CGFloat(totalPixelWidth) * pixelSize
        let height = 7.0 * pixelSize

        Canvas { context, _ in
            var cursorX = 0
            for ch in uppercasedChars {
                let rows = Self.glyphs[ch] ?? Self.glyphs[" "]!
                let glyphWidth = rows.first?.count ?? 3
                for (rowIdx, line) in rows.enumerated() {
                    for (colIdx, pixel) in line.enumerated() where pixel == "X" {
                        let x0 = round(CGFloat(cursorX + colIdx) * pixelSize)
                        let y0 = round(CGFloat(rowIdx) * pixelSize)
                        let x1 = round(CGFloat(cursorX + colIdx + 1) * pixelSize)
                        let y1 = round(CGFloat(rowIdx + 1) * pixelSize)
                        let rect = CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
                        context.fill(Path(rect), with: .color(color))
                    }
                }
                cursorX += glyphWidth + letterSpacingPixels
            }
        }
        .frame(width: width, height: height)
        .accessibilityLabel(text)
    }
}
