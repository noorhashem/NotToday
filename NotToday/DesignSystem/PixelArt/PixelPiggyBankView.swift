import SwiftUI

/// Crisp pixel-art pink piggy bank rendered using the exact 13 SVG rectangle
/// coordinates from Figma node `1:1934` (`40x36` viewBox).
struct PixelPiggyBankView: View {
    var size: CGFloat = 40

    private struct PixelRect {
        let x: CGFloat
        let y: CGFloat
        let w: CGFloat
        let h: CGFloat
        let color: Color
    }

    // Exact coordinates in Figma's 40x36 SVG coordinate space
    private static let rects: [PixelRect] = [
        // Left & right ears
        PixelRect(x: 7.5, y: 3.0, w: 5.0, h: 5.0, color: ThemeColors.piggyBody),
        PixelRect(x: 25.0, y: 3.0, w: 5.0, h: 5.0, color: ThemeColors.piggyBody),
        // Coin slot
        PixelRect(x: 15.0, y: 5.5, w: 7.5, h: 2.5, color: ThemeColors.piggySlot),
        // Rounded body layers
        PixelRect(x: 7.5, y: 8.0, w: 22.5, h: 17.5, color: ThemeColors.piggyHighlight),
        PixelRect(x: 5.0, y: 10.5, w: 27.5, h: 12.5, color: ThemeColors.piggyHighlight),
        // Snout & nostril
        PixelRect(x: 32.5, y: 13.0, w: 5.0, h: 7.5, color: ThemeColors.piggyBody),
        PixelRect(x: 35.0, y: 15.5, w: 2.5, h: 2.5, color: ThemeColors.piggySlot),
        // Eye
        PixelRect(x: 25.0, y: 13.0, w: 2.5, h: 2.5, color: ThemeColors.piggyEye),
        // Curly tail
        PixelRect(x: 2.5, y: 13.0, w: 2.5, h: 2.5, color: ThemeColors.piggyBody),
        PixelRect(x: 0.0, y: 10.5, w: 2.5, h: 2.5, color: ThemeColors.piggyBody),
        // Back shine highlight
        PixelRect(x: 10.0, y: 10.5, w: 5.0, h: 2.5, color: ThemeColors.piggySnout),
        // Legs
        PixelRect(x: 10.0, y: 25.5, w: 5.0, h: 7.5, color: ThemeColors.piggyBody),
        PixelRect(x: 22.5, y: 25.5, w: 5.0, h: 7.5, color: ThemeColors.piggyBody)
    ]

    var body: some View {
        Canvas { context, canvasSize in
            let scaleX = canvasSize.width / 40.0
            let scaleY = canvasSize.height / 36.0

            for item in Self.rects {
                let x0 = round(item.x * scaleX)
                let y0 = round(item.y * scaleY)
                let x1 = round((item.x + item.w) * scaleX)
                let y1 = round((item.y + item.h) * scaleY)
                let rect = CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
                context.fill(Path(rect), with: .color(item.color))
            }
        }
        .frame(width: size, height: size * (36.0 / 40.0))
        .accessibilityHidden(true)
    }
}
