import Foundation
import SwiftData

@Model
final class DepositLog {
    @Attribute(.unique) var id: UUID
    /// Positive for top-ups, negative for removals.
    var amountUSD: Double
    var loggedAmountInUserCurrency: Double
    var currencyCode: String
    var timestamp: Date
    var goalNameSnapshot: String
    var goalEmojiSnapshot: String
    var goal: SavingsGoal?

    init(
        id: UUID = UUID(),
        amountUSD: Double,
        loggedAmountInUserCurrency: Double,
        currencyCode: String,
        timestamp: Date = Date(),
        goalNameSnapshot: String,
        goalEmojiSnapshot: String,
        goal: SavingsGoal? = nil
    ) {
        self.id = id
        self.amountUSD = amountUSD
        self.loggedAmountInUserCurrency = loggedAmountInUserCurrency
        self.currencyCode = currencyCode
        self.timestamp = timestamp
        self.goalNameSnapshot = goalNameSnapshot
        self.goalEmojiSnapshot = goalEmojiSnapshot
        self.goal = goal
    }

    var effectiveEmoji: String {
        goal?.emoji ?? goalEmojiSnapshot
    }

    var effectiveGoalName: String {
        goal?.name ?? goalNameSnapshot
    }
}

/// Pure calendar aggregation helper used by SavingsCalendarView and unit tests.
enum CalendarAggregator {
    struct DaySummary: Identifiable {
        let date: Date
        let emojis: [String]
        let deposits: [DepositLog]
        let totalUSD: Double

        var id: Date { date }
    }

    static func positiveDeposits(
        from logs: [DepositLog],
        inMonth monthDate: Date,
        calendar: Calendar = .current
    ) -> [DepositLog] {
        let targetComponents = calendar.dateComponents([.year, .month], from: monthDate)
        return logs
            .filter { log in
                guard log.amountUSD > 0 else { return false }
                let logComponents = calendar.dateComponents([.year, .month], from: log.timestamp)
                return logComponents.year == targetComponents.year && logComponents.month == targetComponents.month
            }
            .sorted { $0.timestamp > $1.timestamp }
    }

    static func daySummaries(
        from logs: [DepositLog],
        inMonth monthDate: Date,
        calendar: Calendar = .current
    ) -> [Date: DaySummary] {
        let monthly = positiveDeposits(from: logs, inMonth: monthDate, calendar: calendar)
        let grouped = Dictionary(grouping: monthly) { calendar.startOfDay(for: $0.timestamp) }

        var result: [Date: DaySummary] = [:]
        for (day, dayLogs) in grouped {
            var seenEmojis = Set<String>()
            var orderedEmojis: [String] = []
            // Sort chronologically within day so emoji order is deterministic
            for log in dayLogs.sorted(by: { $0.timestamp < $1.timestamp }) {
                let emoji = log.effectiveEmoji
                if !seenEmojis.contains(emoji) {
                    seenEmojis.insert(emoji)
                    orderedEmojis.append(emoji)
                }
            }
            let total = dayLogs.reduce(0) { $0 + $1.amountUSD }
            result[day] = DaySummary(
                date: day,
                emojis: orderedEmojis,
                deposits: dayLogs.sorted(by: { $0.timestamp > $1.timestamp }),
                totalUSD: total
            )
        }
        return result
    }

    static func monthlyTotalUSD(
        from logs: [DepositLog],
        inMonth monthDate: Date,
        calendar: Calendar = .current
    ) -> Double {
        positiveDeposits(from: logs, inMonth: monthDate, calendar: calendar)
            .reduce(0) { $0 + $1.amountUSD }
    }
}
