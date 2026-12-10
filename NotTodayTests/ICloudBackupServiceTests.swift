import SwiftData
import XCTest
@testable import NotToday

private final class MockBackupProvider: BackupStorageProvider, @unchecked Sendable {
    var isICloudBacked: Bool { true }
    var storedData: Data?

    func write(_ data: Data) async throws {
        storedData = data
    }

    func read() async throws -> Data {
        guard let storedData else { throw BackupError.noBackupFound }
        return storedData
    }
}

@MainActor
final class ICloudBackupServiceTests: XCTestCase {
    func testOnDiskProductionModelContainerInitializesCleanly() throws {
        let tempStoreName = "TestStore-\(UUID().uuidString).store"
        let appSupport = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let storeURL = appSupport.appendingPathComponent(tempStoreName)
        defer { ModelContainerFactory.removeStoreFiles(at: storeURL) }

        let container = try ModelContainerFactory.makeProductionContainer(storeFilename: tempStoreName)
        let context = container.mainContext
        let goal = SavingsGoal(name: "On-Disk Goal", emoji: "★", targetAmountUSD: 200)
        context.insert(goal)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<SavingsGoal>())
        XCTAssertEqual(fetched.count, 1)
    }

    func testBackupAndRestoreRoundTrip() async throws {
        let schema = Schema([SavingsGoal.self, DepositLog.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = container.mainContext

        let goal = SavingsGoal(
            name: "Kyoto Trip",
            emoji: "⛺",
            targetAmountUSD: 1080,
            savedAmountUSD: 0,
            originalCurrencyCode: "EUR",
            originalTargetAmount: 1000
        )
        context.insert(goal)
        goal.applyDelta(amountUSD: 50, userAmount: 50, currency: .usd)
        try context.save()

        let suiteName = "NotToday.BackupTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let mockProvider = MockBackupProvider()
        let service = ICloudBackupService(provider: mockProvider, userDefaults: defaults)

        _ = try await service.backup(modelContext: context, mainCurrency: .eur)
        XCTAssertNotNil(mockProvider.storedData)

        // Wipe local database to simulate reinstall / phone switch
        context.delete(goal)
        try context.save()
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavingsGoal>()).count, 0)

        let summary = try await service.retrieve(into: context)
        XCTAssertEqual(summary.goalsRestored, 1)
        XCTAssertEqual(summary.depositsRestored, 1)
        XCTAssertEqual(summary.mainCurrencyCode, "EUR")

        let restoredGoals = try context.fetch(FetchDescriptor<SavingsGoal>())
        XCTAssertEqual(restoredGoals.count, 1)
        XCTAssertEqual(restoredGoals.first?.name, "Kyoto Trip")
        XCTAssertEqual(restoredGoals.first?.savedAmountUSD ?? 0, 50, accuracy: 0.001)
    }
}
