import SwiftUI

enum SpeedDialMode: Equatable {
    case add
    case remove

    var prefix: String {
        switch self {
        case .add: return "+"
        case .remove: return "-"
        }
    }
}

struct SpeedDialView: View {
    let mode: SpeedDialMode
    let currency: Currency
    let onSelectPreset: (Double) -> Void
    let onSelectCustom: () -> Void

    private let presets: [Double] = [10, 20, 50]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(presets, id: \.self) { amount in
                Button {
                    onSelectPreset(amount)
                } label: {
                    Text("\(mode.prefix)\(currency.format(amount))")
                        .font(ThemeTypography.pixelSm)
                        .monospacedDigit()
                        .foregroundStyle(
                            mode == .add ? ThemeColors.onSecondaryContainer : ThemeColors.onErrorContainer
                        )
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule(style: .continuous)
                                .fill(
                                    mode == .add
                                    ? ThemeColors.secondaryContainer
                                    : ThemeColors.errorContainer
                                )
                        )
                }
                .buttonStyle(.plain)
            }

            Button {
                onSelectCustom()
            } label: {
                Text("Custom")
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.onSurface)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        Capsule(style: .continuous)
                            .fill(ThemeColors.surfaceContainerHigh)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            Capsule(style: .continuous)
                .fill(ThemeColors.cardSurface)
                .shadow(color: Color.black.opacity(0.14), radius: 12, x: 0, y: 4)
        )
        .overlay(
            Capsule(style: .continuous)
                .stroke(ThemeColors.outlineVariant.opacity(0.65), lineWidth: 1)
        )
    }
}
