import SwiftUI

/// Pixel-art party popper rendered from the exact 24 SVG vector rectangles
/// in Figma node `1:3318` (`96x96` viewBox), vibrating during Goal Reached celebration.
struct PixelPartyPopperView: View {
    @State private var wiggle = false

    private struct PixelRect {
        let x: CGFloat
        let y: CGFloat
        let w: CGFloat
        let h: CGFloat
        let color: Color
    }

    // Exact 96x96 coordinate rectangles from Figma node `1:3318`
    private static let rects: [PixelRect] = [
        // Bursting pixel confetti squares
        PixelRect(x: 36, y: 6, w: 12, h: 12, color: ThemeColors.progressGreen),
        PixelRect(x: 60, y: 6, w: 12, h: 12, color: ThemeColors.marigold),
        PixelRect(x: 78, y: 18, w: 12, h: 12, color: ThemeColors.skyCyan),
        PixelRect(x: 84, y: 36, w: 12, h: 12, color: ThemeColors.piggyBody),
        PixelRect(x: 72, y: 54, w: 12, h: 12, color: ThemeColors.progressGreen),
        PixelRect(x: 54, y: 18, w: 12, h: 6, color: ThemeColors.indigoPrimary),
        PixelRect(x: 66, y: 30, w: 12, h: 12, color: ThemeColors.marigold),
        PixelRect(x: 48, y: 36, w: 12, h: 6, color: ThemeColors.piggyBody),
        // Cone rim (#9E6E00)
        PixelRect(x: 30, y: 36, w: 6, h: 6, color: ThemeColors.coinGoldShade),
        PixelRect(x: 36, y: 42, w: 6, h: 6, color: ThemeColors.coinGoldShade),
        PixelRect(x: 42, y: 48, w: 6, h: 6, color: ThemeColors.coinGoldShade),
        PixelRect(x: 48, y: 54, w: 6, h: 6, color: ThemeColors.coinGoldShade),
        PixelRect(x: 54, y: 60, w: 6, h: 6, color: ThemeColors.coinGoldShade),
        // Striped party cone (#FFBC42 + #5E60CE + #9E6E00)
        PixelRect(x: 24, y: 42, w: 12, h: 12, color: ThemeColors.marigold),
        PixelRect(x: 36, y: 48, w: 12, h: 12, color: ThemeColors.indigoPrimary),
        PixelRect(x: 42, y: 54, w: 12, h: 12, color: ThemeColors.marigold),
        PixelRect(x: 18, y: 48, w: 12, h: 12, color: ThemeColors.indigoPrimary),
        PixelRect(x: 30, y: 54, w: 12, h: 12, color: ThemeColors.marigold),
        PixelRect(x: 36, y: 60, w: 12, h: 12, color: ThemeColors.indigoPrimary),
        PixelRect(x: 18, y: 60, w: 18, h: 12, color: ThemeColors.marigold),
        PixelRect(x: 24, y: 66, w: 12, h: 12, color: ThemeColors.indigoPrimary),
        PixelRect(x: 12, y: 66, w: 12, h: 12, color: ThemeColors.marigold),
        PixelRect(x: 12, y: 72, w: 12, h: 12, color: ThemeColors.coinGoldShade),
        PixelRect(x: 6, y: 78, w: 12, h: 12, color: ThemeColors.marigold)
    ]

    var body: some View {
        Canvas { context, canvasSize in
            let scaleX = canvasSize.width / 96.0
            let scaleY = canvasSize.height / 96.0

            for item in Self.rects {
                let x0 = round(item.x * scaleX)
                let y0 = round(item.y * scaleY)
                let x1 = round((item.x + item.w) * scaleX)
                let y1 = round((item.y + item.h) * scaleY)
                let rect = CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
                context.fill(Path(rect), with: .color(item.color))
            }
        }
        .frame(width: 96, height: 96)
        .rotationEffect(.degrees(wiggle ? 6 : -6))
        .offset(x: wiggle ? 2 : -2, y: wiggle ? -2 : 2)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.14).repeatForever(autoreverses: true)) {
                wiggle = true
            }
        }
        .accessibilityHidden(true)
    }
}
