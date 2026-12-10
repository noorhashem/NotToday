import SwiftData
import XCTest
@testable import NotToday

final class SavingsGoalLogicTests: XCTestCase {
    @MainActor
    func testDeletingGoalCascadesDepositLogs() throws {
        let schema = Schema([SavingsGoal.self, DepositLog.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = container.mainContext

        let goal = SavingsGoal(name: "Weekend Cabin", emoji: "⛺", targetAmountUSD: 900)
        context.insert(goal)
        goal.applyDelta(amountUSD: 50, userAmount: 50, currency: .usd)
        goal.applyDelta(amountUSD: 20, userAmount: 20, currency: .usd)
        try context.save()

        XCTAssertEqual(try context.fetch(FetchDescriptor<SavingsGoal>()).count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<DepositLog>()).count, 2)

        context.delete(goal)
        try context.save()

        XCTAssertEqual(try context.fetch(FetchDescriptor<SavingsGoal>()).count, 0)
        XCTAssertEqual(try context.fetch(FetchDescriptor<DepositLog>()).count, 0)
    }
    func testProgressClampingAndThresholdDetection() {
        let goal = SavingsGoal(name: "First Car Fund", emoji: "⛵", targetAmountUSD: 100)
        XCTAssertEqual(goal.progress, 0, accuracy: 0.0001)
        XCTAssertFalse(goal.isReached)

        let first = goal.applyDelta(amountUSD: 60, userAmount: 60, currency: .usd)
        XCTAssertEqual(goal.savedAmountUSD, 60, accuracy: 0.0001)
        XCTAssertEqual(goal.progressPercentage, 60)
        XCTAssertFalse(first.didJustReachGoal)

        // Crossing 100% triggers didJustReachGoal exactly once
        let second = goal.applyDelta(amountUSD: 50, userAmount: 50, currency: .usd)
        XCTAssertEqual(goal.savedAmountUSD, 110, accuracy: 0.0001)
        XCTAssertEqual(goal.progress, 1.0, accuracy: 0.0001)
        XCTAssertEqual(goal.progressPercentage, 100)
        XCTAssertTrue(second.didJustReachGoal)

        // Adding more after already reached does NOT re-trigger
        let third = goal.applyDelta(amountUSD: 10, userAmount: 10, currency: .usd)
        XCTAssertFalse(third.didJustReachGoal)
    }

    func testRemovalClampedAtZero() {
        let goal = SavingsGoal(name: "Rainy Day", emoji: "☔", targetAmountUSD: 500, savedAmountUSD: 30)
        let result = goal.applyDelta(amountUSD: -50, userAmount: 50, currency: .usd)

        XCTAssertEqual(goal.savedAmountUSD, 0, accuracy: 0.0001)
        XCTAssertEqual(result.log?.amountUSD ?? 0, -30, accuracy: 0.0001)
        XCTAssertFalse(result.didJustReachGoal)

        // Removing again when already at 0 produces no log
        let noOp = goal.applyDelta(amountUSD: -10, userAmount: 10, currency: .usd)
        XCTAssertNil(noOp.log)
    }

    func testAmountInputValidator() {
        XCTAssertEqual(AmountInputValidator.sanitize("35abc.5.2"), "35.52")
        XCTAssertEqual(AmountInputValidator.sanitize(",75"), "0.75")
        XCTAssertEqual(AmountInputValidator.sanitize("120.5", allowDecimals: false), "1205")

        XCTAssertEqual(AmountInputValidator.parsePositiveDouble("35.5") ?? 0, 35.5, accuracy: 0.0001)
        XCTAssertEqual(AmountInputValidator.parsePositiveDouble("12,25") ?? 0, 12.25, accuracy: 0.0001)
        XCTAssertNil(AmountInputValidator.parsePositiveDouble("0"))
        XCTAssertNil(AmountInputValidator.parsePositiveDouble(""))
    }
}
