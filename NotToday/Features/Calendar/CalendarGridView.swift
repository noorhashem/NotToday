import SwiftUI

struct CalendarGridView: View {
    let displayedMonth: Date
    let daySummaries: [Date: CalendarAggregator.DaySummary]
    @Binding var selectedDay: Date?

    private let calendar = Calendar.current
    private let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    private var leadingBlankCount: Int {
        guard let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth)) else {
            return 0
        }
        let weekday = calendar.component(.weekday, from: firstOfMonth) // 1 = Sun ... 7 = Sat
        return weekday - 1
    }

    private var daysInMonth: [Date] {
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth),
              let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth)) else {
            return []
        }
        return range.compactMap { day -> Date? in
            calendar.date(byAdding: .day, value: day - 1, to: firstOfMonth)
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(weekdays, id: \.self) { label in
                    Text(label)
                        .font(ThemeTypography.labelSm)
                        .foregroundStyle(ThemeColors.onSurfaceVariant)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(0..<leadingBlankCount, id: \.self) { _ in
                    Color.clear
                        .frame(height: 52)
                }

                ForEach(daysInMonth, id: \.self) { date in
                    let normalized = calendar.startOfDay(for: date)
                    let summary = daySummaries[normalized]
                    let isSelected = selectedDay.map { calendar.isDate($0, inSameDayAs: normalized) } ?? false
                    let hasDeposits = summary != nil

                    Button {
                        HapticManager.selectionFeedback()
                        if isSelected {
                            selectedDay = nil
                        } else {
                            selectedDay = normalized
                        }
                    } label: {
                        VStack(spacing: 3) {
                            Text("\(calendar.component(.day, from: date))")
                                .font(ThemeTypography.labelSm)
                                .foregroundStyle(
                                    isSelected ? ThemeColors.primary : ThemeColors.onSurface
                                )

                            if let emojis = summary?.emojis, !emojis.isEmpty {
                                Text(emojis.prefix(3).joined())
                                    .font(.system(size: 11))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            } else {
                                Color.clear.frame(height: 14)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(cellBackground(isSelected: isSelected, hasDeposits: hasDeposits))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(
                                    cellBorder(isSelected: isSelected, hasDeposits: hasDeposits),
                                    lineWidth: isSelected || hasDeposits ? 1.25 : 0
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .tactileCard(cornerRadius: 20, padding: 14)
    }

    private func cellBackground(isSelected: Bool, hasDeposits: Bool) -> Color {
        if isSelected {
            return ThemeColors.calendarSelectedTint
        } else if hasDeposits {
            return ThemeColors.calendarDepositTint
        } else {
            return ThemeColors.surfaceContainerLow
        }
    }

    private func cellBorder(isSelected: Bool, hasDeposits: Bool) -> Color {
        if isSelected {
            return ThemeColors.indigoPrimary
        } else if hasDeposits {
            return ThemeColors.progressGreen.opacity(0.65)
        } else {
            return .clear
        }
    }
}
