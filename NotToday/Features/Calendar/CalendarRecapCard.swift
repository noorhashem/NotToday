import SwiftUI

struct CalendarRecapCard: View {
    let displayedMonth: Date
    let selectedDay: Date?
    let selectedDaySummary: CalendarAggregator.DaySummary?
    let monthlyDeposits: [DepositLog]
    let monthlyTotalUSD: Double
    let currency: Currency
    let exchangeRateService: ExchangeRateService
    let onClearSelectedDay: () -> Void

    private static let dayFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .medium
        return df
    }()

    private static let monthFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "MMMM yyyy"
        return df
    }()

    private static let shortDayFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "MMM d"
        return df
    }()

    var body: some View {
        if let selectedDay {
            selectedDayCard(for: selectedDay)
        } else {
            monthlyRecapCard
        }
    }

    private func selectedDayCard(for day: Date) -> some View {
        let deposits = selectedDaySummary?.deposits ?? []
        let totalDisplay = exchangeRateService.fromUSD(selectedDaySummary?.totalUSD ?? 0, to: currency)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(Self.dayFormatter.string(from: day))
                        .font(ThemeTypography.titleMd)
                        .foregroundStyle(ThemeColors.onSurface)

                    Text("\(deposits.count) \(deposits.count == 1 ? "deposit" : "deposits") logged")
                        .font(ThemeTypography.labelSm)
                        .foregroundStyle(ThemeColors.onSurfaceVariant)
                }

                Spacer()

                Text("+\(currency.format(totalDisplay))")
                    .font(ThemeTypography.pixelMd)
                    .monospacedDigit()
                    .foregroundStyle(ThemeColors.secondary)
            }

            if deposits.isEmpty {
                Text("No savings logged on this day.")
                    .font(ThemeTypography.bodyMd)
                    .foregroundStyle(ThemeColors.onSurfaceVariant)
                    .padding(.vertical, 6)
            } else {
                VStack(spacing: 8) {
                    ForEach(deposits) { log in
                        depositRow(log: log, showDate: false)
                    }
                }
            }

            Button {
                HapticManager.selectionFeedback()
                onClearSelectedDay()
            } label: {
                Text("Show full month recap")
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule(style: .continuous)
                            .fill(ThemeColors.surfaceContainerHigh)
                    )
            }
            .buttonStyle(.plain)
        }
        .tactileCard(cornerRadius: 20, padding: 16)
    }

    private var monthlyRecapCard: some View {
        let totalDisplay = exchangeRateService.fromUSD(monthlyTotalUSD, to: currency)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(Self.monthFormatter.string(from: displayedMonth)) Recap")
                        .font(ThemeTypography.titleMd)
                        .foregroundStyle(ThemeColors.onSurface)

                    Text("\(monthlyDeposits.count) \(monthlyDeposits.count == 1 ? "deposit" : "deposits") logged")
                        .font(ThemeTypography.labelSm)
                        .foregroundStyle(ThemeColors.onSurfaceVariant)
                }

                Spacer()

                Text("+\(currency.format(totalDisplay))")
                    .font(ThemeTypography.pixelMd)
                    .monospacedDigit()
                    .foregroundStyle(ThemeColors.secondary)
            }

            if monthlyDeposits.isEmpty {
                Text("No deposits logged in \(Self.monthFormatter.string(from: displayedMonth)) yet.")
                    .font(ThemeTypography.bodyMd)
                    .foregroundStyle(ThemeColors.onSurfaceVariant)
                    .padding(.vertical, 6)
            } else {
                VStack(spacing: 8) {
                    ForEach(monthlyDeposits) { log in
                        depositRow(log: log, showDate: true)
                    }
                }
            }
        }
        .tactileCard(cornerRadius: 20, padding: 16)
    }

    private func depositRow(log: DepositLog, showDate: Bool) -> some View {
        let displayAmount = exchangeRateService.fromUSD(log.amountUSD, to: currency)

        return HStack(spacing: 10) {
            Text(log.effectiveEmoji)
                .font(.system(size: 16))

            VStack(alignment: .leading, spacing: 1) {
                Text(log.effectiveGoalName)
                    .font(ThemeTypography.bodyMd)
                    .foregroundStyle(ThemeColors.onSurface)
                    .lineLimit(1)

                if showDate {
                    Text(Self.shortDayFormatter.string(from: log.timestamp))
                        .font(ThemeTypography.labelSm)
                        .foregroundStyle(ThemeColors.onSurfaceVariant)
                }
            }

            Spacer()

            Text("+\(currency.format(displayAmount))")
                .font(ThemeTypography.pixelSm)
                .monospacedDigit()
                .foregroundStyle(ThemeColors.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(ThemeColors.surfaceContainerLow)
        )
    }
}
