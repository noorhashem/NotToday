import SwiftUI

struct GoalReachedOverlay: View {
    let goalName: String
    let goalEmoji: String
    let onDismiss: () -> Void

    @State private var appearScale: CGFloat = 0.88

    var body: some View {
        ZStack {
            Color.black.opacity(0.48)
                .ignoresSafeArea()

            PixelConfettiCanvas(count: 68)

            VStack(spacing: 18) {
                // Top goal reached badge pill
                Text("\(goalName) \(goalEmoji) · 100% Reached")
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.onSurface)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(
                        Capsule(style: .continuous)
                            .fill(ThemeColors.surfaceContainerLow)
                    )
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(ThemeColors.outlineVariant.opacity(0.6), lineWidth: 1)
                    )

                // Shaking pixel party popper with overlapping pixel piggy bank at bottom center
                ZStack(alignment: .bottom) {
                    PixelPartyPopperView()
                        .padding(.bottom, 18)

                    PixelPiggyBankView(size: 52)
                        .offset(y: 4)
                }
                .frame(height: 118)

                Text("YOU DID IT!")
                    .font(ThemeTypography.pixelLg)
                    .foregroundStyle(ThemeColors.progressGreen)
                    .tracking(1)

                Button("Keep Saving", action: onDismiss)
                    .buttonStyle(PrimaryPillButtonStyle(
                        backgroundColor: ThemeColors.primary,
                        foregroundColor: ThemeColors.onPrimary
                    ))
                    .padding(.top, 4)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(ThemeColors.cardSurface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(ThemeColors.outlineVariant.opacity(0.65), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.28), radius: 28, x: 0, y: 14)
            .padding(.horizontal, 26)
            .scaleEffect(appearScale)
        }
        .onAppear {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                appearScale = 1.0
            }
        }
    }
}
