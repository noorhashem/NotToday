import SwiftData
import SwiftUI

struct SavingsCalendarView: View {
    @Environment(AppState.self) private var appState
    @Query(sort: [SortDescriptor(\DepositLog.timestamp, order: .reverse)])
    private var allLogs: [DepositLog]

    @State private var displayedMonth: Date = Calendar.current.date(
        from: Calendar.current.dateComponents([.year, .month], from: Date())
    ) ?? Date()
    @State private var selectedDay: Date?

    private let calendar = Calendar.current

    private static let monthTitleFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "MMMM yyyy"
        return df
    }()

    var body: some View {
        let currency = appState.mainCurrency
        let daySummaries = CalendarAggregator.daySummaries(from: allLogs, inMonth: displayedMonth, calendar: calendar)
        let monthlyDeposits = CalendarAggregator.positiveDeposits(from: allLogs, inMonth: displayedMonth, calendar: calendar)
        let monthlyTotalUSD = CalendarAggregator.monthlyTotalUSD(from: allLogs, inMonth: displayedMonth, calendar: calendar)
        let monthlyTotalDisplay = appState.exchangeRateService.fromUSD(monthlyTotalUSD, to: currency)

        let selectedSummary = selectedDay.flatMap { daySummaries[calendar.startOfDay(for: $0)] }

        ZStack {
            ThemeColors.appBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    headerView(monthlyTotalDisplay: monthlyTotalDisplay, currency: currency)

                    monthSwitcher

                    CalendarGridView(
                        displayedMonth: displayedMonth,
                        daySummaries: daySummaries,
                        selectedDay: $selectedDay
                    )

                    CalendarRecapCard(
                        displayedMonth: displayedMonth,
                        selectedDay: selectedDay,
                        selectedDaySummary: selectedSummary,
                        monthlyDeposits: monthlyDeposits,
                        monthlyTotalUSD: monthlyTotalUSD,
                        currency: currency,
                        exchangeRateService: appState.exchangeRateService,
                        onClearSelectedDay: {
                            selectedDay = nil
                        }
                    )
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 28)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            resetToCurrentMonth()
        }
        .onChange(of: appState.selectedTab) { _, newTab in
            if newTab == .calendar {
                resetToCurrentMonth()
            }
        }
    }

    private func resetToCurrentMonth() {
        displayedMonth = calendar.date(
            from: calendar.dateComponents([.year, .month], from: Date())
        ) ?? Date()
        selectedDay = nil
    }

    private func headerView(monthlyTotalDisplay: Double, currency: Currency) -> some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Savings Calendar")
                    .font(ThemeTypography.headlineLgMobile)
                    .foregroundStyle(ThemeColors.onSurface)

                Text("Days marked with goal emojis")
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.onSurfaceVariant)
            }

            Spacer()

            // Green bubble showing total saved on this month
            HStack(spacing: 6) {
                Text("+\(currency.format(monthlyTotalDisplay))")
                    .font(ThemeTypography.pixelSm)
                    .monospacedDigit()
                    .foregroundStyle(ThemeColors.secondary)

                PixelCoinView(progress: 1.0, size: 18)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                Capsule(style: .continuous)
                    .fill(ThemeColors.progressGreen.opacity(0.16))
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(ThemeColors.progressGreen.opacity(0.65), lineWidth: 1)
            )
        }
    }

    private var monthSwitcher: some View {
        HStack {
            Button {
                stepMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ThemeColors.onSurface)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(ThemeColors.surfaceContainerHigh))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Previous month")

            Spacer()

            Text(Self.monthTitleFormatter.string(from: displayedMonth))
                .font(ThemeTypography.titleMd)
                .foregroundStyle(ThemeColors.onSurface)

            Spacer()

            Button {
                stepMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ThemeColors.onSurface)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(ThemeColors.surfaceContainerHigh))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Next month")
        }
        .tactileCard(cornerRadius: 18, padding: 10)
    }

    private func stepMonth(by delta: Int) {
        HapticManager.selectionFeedback()
        if let next = calendar.date(byAdding: .month, value: delta, to: displayedMonth) {
            displayedMonth = next
            selectedDay = nil
        }
    }
}
