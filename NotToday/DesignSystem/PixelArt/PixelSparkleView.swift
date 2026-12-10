import SwiftUI

/// Twinkling yellow pixel-art sparkles that burst at the leading edge
/// of the green progress bar when a deposit is added.
struct PixelSparkleView: View {
    let triggerID: UUID

    @State private var phase: CGFloat = 0
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            sparkleStar(color: ThemeColors.sparkleYellow, size: 12)
                .offset(x: -4 - phase * 6, y: -10 - phase * 10)
                .scaleEffect(0.6 + phase * 0.6)

            sparkleStar(color: ThemeColors.marigold, size: 10)
                .offset(x: 8 + phase * 10, y: -12 - phase * 8)
                .scaleEffect(0.5 + phase * 0.7)

            sparkleStar(color: .white, size: 8)
                .offset(x: 2 + phase * 4, y: 10 + phase * 6)
                .scaleEffect(0.5 + phase * 0.5)

            pixelDot(color: ThemeColors.sparkleYellow, size: 4)
                .offset(x: -10 - phase * 8, y: 4 + phase * 5)

            pixelDot(color: ThemeColors.marigold, size: 4)
                .offset(x: 12 + phase * 8, y: 2 + phase * 7)
        }
        .opacity(opacity)
        .allowsHitTesting(false)
        .onChange(of: triggerID) { _, _ in
            runBurst()
        }
        .onAppear {
            // Do not burst on initial render unless triggered after appear
        }
    }

    private func runBurst() {
        phase = 0
        opacity = 1
        withAnimation(.easeOut(duration: 0.45)) {
            phase = 1
        }
        withAnimation(.easeIn(duration: 0.25).delay(0.3)) {
            opacity = 0
        }
    }

    private func sparkleStar(color: Color, size: CGFloat) -> some View {
        Canvas { context, canvasSize in
            let unit = canvasSize.width / 5.0
            let coords = [
                (2, 0), (2, 1), (0, 2), (1, 2), (2, 2), (3, 2), (4, 2), (2, 3), (2, 4)
            ]
            for (x, y) in coords {
                let rect = CGRect(
                    x: floor(CGFloat(x) * unit),
                    y: floor(CGFloat(y) * unit),
                    width: ceil(unit),
                    height: ceil(unit)
                )
                context.fill(Path(rect), with: .color(color))
            }
        }
        .frame(width: size, height: size)
    }

    private func pixelDot(color: Color, size: CGFloat) -> some View {
        Rectangle()
            .fill(color)
            .frame(width: size, height: size)
    }
}
