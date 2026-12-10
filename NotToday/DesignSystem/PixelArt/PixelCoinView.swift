import SwiftUI

/// Isometric 3D pixel-art gold `"1"` coin backed by `PixelCoin` in `Assets.xcassets`.
/// On goal rows, the full-gold coin fills smoothly from bottom to top over a subtle
/// muted coin silhouette proportionally to `progress` (`0.0...1.0`).
struct PixelCoinView: View {
    var progress: Double
    var size: CGFloat = 24

    var body: some View {
        let clamped = min(max(progress, 0), 1)

        ZStack {
            if clamped < 0.999 {
                Image("PixelCoin")
                    .resizable()
                    .interpolation(.high)
                    .antialiased(true)
                    .scaledToFit()
                    .saturation(0.15)
                    .opacity(0.45)
            }

            if clamped > 0 {
                Image("PixelCoin")
                    .resizable()
                    .interpolation(.high)
                    .antialiased(true)
                    .scaledToFit()
                    .mask(alignment: .bottom) {
                        Rectangle()
                            .frame(width: size, height: size * clamped)
                    }
            }
        }
        .frame(width: size, height: size)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: clamped)
        .accessibilityLabel("Coin at \(Int((clamped * 100).rounded())) percent")
    }
}
