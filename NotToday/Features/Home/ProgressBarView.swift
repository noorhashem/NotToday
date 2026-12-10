import SwiftUI

struct ProgressBarView: View {
    var progress: Double
    var sparkleTrigger: UUID
    var hasTriggeredSparkle: Bool

    @State private var shakeOffset: CGFloat = 0

    var body: some View {
        let clamped = min(max(progress, 0), 1)

        GeometryReader { geo in
            let fillWidth = max(clamped > 0 ? 10 : 0, geo.size.width * clamped)

            ZStack(alignment: .leading) {
                Capsule(style: .continuous)
                    .fill(ThemeColors.progressTrack)
                    .frame(height: 10)

                Capsule(style: .continuous)
                    .fill(ThemeColors.progressGreen)
                    .frame(width: fillWidth, height: 10)
                    .animation(.spring(response: 0.35, dampingFraction: 0.78), value: clamped)

                if hasTriggeredSparkle {
                    PixelSparkleView(triggerID: sparkleTrigger)
                        .position(x: min(max(fillWidth, 8), geo.size.width - 8), y: 5)
                }
            }
        }
        .frame(height: 10)
        .offset(x: shakeOffset)
        .onChange(of: sparkleTrigger) { _, _ in
            runVibrateAnimation()
        }
    }

    private func runVibrateAnimation() {
        let steps: [(delay: TimeInterval, offset: CGFloat)] = [
            (0.00, -4),
            (0.06, 4),
            (0.12, -3),
            (0.18, 3),
            (0.24, -2),
            (0.30, 2),
            (0.36, 0)
        ]
        for step in steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + step.delay) {
                withAnimation(.easeInOut(duration: 0.055)) {
                    shakeOffset = step.offset
                }
            }
        }
    }
}
