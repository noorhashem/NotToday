import SwiftUI

struct PiggyToastData: Identifiable, Equatable {
    let id = UUID()
    let formattedDelta: String
    let goalName: String
}

struct PiggyToastView: View {
    let data: PiggyToastData

    @State private var wiggle = false

    var body: some View {
        HStack(spacing: 12) {
            PixelPiggyBankView(size: 36)
                .rotationEffect(.degrees(wiggle ? 9 : -9))
                .offset(y: wiggle ? -3 : 2)

            VStack(alignment: .leading, spacing: 2) {
                Text(data.formattedDelta)
                    .font(ThemeTypography.pixelMd)
                    .monospacedDigit()
                    .foregroundStyle(ThemeColors.secondary)

                Text("\(data.goalName) updated!")
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.onSurfaceVariant)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(
            Capsule(style: .continuous)
                .fill(ThemeColors.cardSurface)
        )
        .overlay(
            Capsule(style: .continuous)
                .stroke(ThemeColors.outlineVariant.opacity(0.75), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.14), radius: 14, x: 0, y: 6)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.18).repeatForever(autoreverses: true)) {
                wiggle = true
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(data.formattedDelta) added to \(data.goalName)")
    }
}
