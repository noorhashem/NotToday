import XCTest
@testable import NotToday

final class CalendarAggregationTests: XCTestCase {
    func testMonthlyFilteringAndEmojiDeduplication() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        func makeDate(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 10) -> Date {
            calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
        }

        let decMonth = makeDate(2026, 12, 1)
        let logs: [DepositLog] = [
            DepositLog(amountUSD: 50, loggedAmountInUserCurrency: 50, currencyCode: "USD", timestamp: makeDate(2026, 12, 9, 9), goalNameSnapshot: "First Car Fund", goalEmojiSnapshot: "⛵"),
            DepositLog(amountUSD: 20, loggedAmountInUserCurrency: 20, currencyCode: "USD", timestamp: makeDate(2026, 12, 9, 12), goalNameSnapshot: "First Car Fund", goalEmojiSnapshot: "⛵"),
            DepositLog(amountUSD: 30, loggedAmountInUserCurrency: 30, currencyCode: "USD", timestamp: makeDate(2026, 12, 9, 14), goalNameSnapshot: "Dog Adoption Kit", goalEmojiSnapshot: "★"),
            // Removal should NOT mark calendar or inflate positive monthly total
            DepositLog(amountUSD: -10, loggedAmountInUserCurrency: -10, currencyCode: "USD", timestamp: makeDate(2026, 12, 10, 10), goalNameSnapshot: "First Car Fund", goalEmojiSnapshot: "⛵"),
            // Different month should be excluded
            DepositLog(amountUSD: 100, loggedAmountInUserCurrency: 100, currencyCode: "USD", timestamp: makeDate(2026, 11, 20, 10), goalNameSnapshot: "Rainy Day", goalEmojiSnapshot: "☔")
        ]

        let summaries = CalendarAggregator.daySummaries(from: logs, inMonth: decMonth, calendar: calendar)
        let dec9 = calendar.startOfDay(for: makeDate(2026, 12, 9))
        let dec10 = calendar.startOfDay(for: makeDate(2026, 12, 10))

        XCTAssertEqual(summaries[dec9]?.emojis, ["⛵", "★"])
        XCTAssertEqual(summaries[dec9]?.deposits.count, 3)
        XCTAssertEqual(summaries[dec9]?.totalUSD ?? 0, 100, accuracy: 0.001)
        XCTAssertNil(summaries[dec10])

        let monthlyTotal = CalendarAggregator.monthlyTotalUSD(from: logs, inMonth: decMonth, calendar: calendar)
        XCTAssertEqual(monthlyTotal, 100, accuracy: 0.001)
    }
}
