import SwiftUI

struct GoalCardView: View {
    let goal: SavingsGoal
    let mainCurrency: Currency
    let exchangeRateService: ExchangeRateService
    let activeDialMode: SpeedDialMode?
    let sparkleTrigger: UUID
    let hasTriggeredSparkle: Bool

    let onToggleDial: (SpeedDialMode) -> Void
    let onQuickAmount: (SpeedDialMode, Double) -> Void
    let onCustomAmount: (SpeedDialMode) -> Void

    var body: some View {
        let savedDisplay = exchangeRateService.fromUSD(goal.savedAmountUSD, to: mainCurrency)
        let targetDisplay = exchangeRateService.fromUSD(goal.targetAmountUSD, to: mainCurrency)

        VStack(alignment: .trailing, spacing: -10) {
            if let mode = activeDialMode {
                SpeedDialView(
                    mode: mode,
                    currency: mainCurrency,
                    onSelectPreset: { amount in
                        onQuickAmount(mode, amount)
                    },
                    onSelectCustom: {
                        onCustomAmount(mode)
                    }
                )
                .padding(.trailing, 8)
                .transition(.scale(scale: 0.88, anchor: .bottomTrailing).combined(with: .opacity))
                .zIndex(2)
            }

            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center, spacing: 12) {
                    goalThumbnail

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text(goal.name)
                                .font(ThemeTypography.titleMd)
                                .foregroundStyle(ThemeColors.onSurface)
                                .lineLimit(2)
                            Text(goal.emoji)
                                .font(.system(size: 17))
                        }

                        Text("Goal \(mainCurrency.format(targetDisplay)) · \(goal.progressPercentage)%")
                            .font(ThemeTypography.labelSm)
                            .foregroundStyle(ThemeColors.onSurfaceVariant)
                    }

                    Spacer(minLength: 8)

                    HStack(spacing: 8) {
                        dialButton(mode: .remove, icon: "minus")
                        dialButton(mode: .add, icon: "plus")
                    }
                }

                HStack(spacing: 12) {
                    ProgressBarView(
                        progress: goal.progress,
                        sparkleTrigger: sparkleTrigger,
                        hasTriggeredSparkle: hasTriggeredSparkle
                    )

                    HStack(spacing: 6) {
                        Text(mainCurrency.format(savedDisplay))
                            .font(ThemeTypography.pixelMd)
                            .monospacedDigit()
                            .foregroundStyle(ThemeColors.onSurface)
                            .lineLimit(1)

                        PixelCoinView(progress: goal.progress, size: 24)
                    }
                }
            }
            .tactileCard(cornerRadius: 20, padding: 16)
        }
        .zIndex(activeDialMode != nil ? 10 : 0)
    }

    @ViewBuilder
    private var goalThumbnail: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(ThemeColors.surfaceContainerLow)

            if let image = PhotoStorageService.loadImage(filename: goal.photoFilename) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else {
                PixelPiggyBankView(size: 38)
            }
        }
        .frame(width: 64, height: 64)
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(
                    ThemeColors.indigoPrimary.opacity(goal.photoFilename == nil ? 0.5 : 0.25),
                    style: StrokeStyle(lineWidth: 1.5, dash: goal.photoFilename == nil ? [5, 4] : [])
                )
        )
    }

    private func dialButton(mode: SpeedDialMode, icon: String) -> some View {
        let isActive = activeDialMode == mode
        let bgColor: Color = {
            if isActive {
                return mode == .add ? ThemeColors.indigoPrimary : ThemeColors.error
            }
            return mode == .add ? ThemeColors.addButtonTintBg : ThemeColors.speedDialButtonBg
        }()
        let fgColor: Color = {
            if isActive { return .white }
            return mode == .add ? ThemeColors.primary : ThemeColors.onSurfaceVariant
        }()

        return Button {
            onToggleDial(mode)
        } label: {
            Image(systemName: isActive ? "xmark" : icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(fgColor)
                .frame(width: 38, height: 38)
                .background(Circle().fill(bgColor))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isActive ? "Close options" : (mode == .add ? "Add money to \(goal.name)" : "Remove money from \(goal.name)"))
    }
}
