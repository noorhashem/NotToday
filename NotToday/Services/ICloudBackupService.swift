import Foundation
import Observation
import SwiftData

// MARK: - Backup Snapshot DTOs

struct BackupSnapshot: Codable, Sendable {
    var schemaVersion: Int = 1
    var exportedAt: Date
    var mainCurrencyCode: String
    var goals: [GoalBackupDTO]
    var deposits: [DepositBackupDTO]
}

struct GoalBackupDTO: Codable, Sendable {
    var id: UUID
    var name: String
    var emoji: String
    var targetAmountUSD: Double
    var savedAmountUSD: Double
    var originalCurrencyCode: String
    var originalTargetAmount: Double
    var photoFilename: String?
    var photoBase64: String?
    var createdAt: Date
    var sortOrder: Int
}

struct DepositBackupDTO: Codable, Sendable {
    var id: UUID
    var goalId: UUID?
    var amountUSD: Double
    var loggedAmountInUserCurrency: Double
    var currencyCode: String
    var timestamp: Date
    var goalNameSnapshot: String
    var goalEmojiSnapshot: String
}

struct RestoreSummary: Sendable {
    let goalsRestored: Int
    let depositsRestored: Int
    let mainCurrencyCode: String
    let exportedAt: Date
}

enum BackupError: LocalizedError {
    case noBackupFound
    case corruptedBackup
    case writeFailed(String)
    case readFailed(String)

    var errorDescription: String? {
        switch self {
        case .noBackupFound:
            return "No iCloud backup was found for your Apple ID yet."
        case .corruptedBackup:
            return "The backup file could not be read."
        case .writeFailed(let detail):
            return "Could not save backup: \(detail)"
        case .readFailed(let detail):
            return "Could not retrieve backup: \(detail)"
        }
    }
}

// MARK: - Storage Provider Abstraction

protocol BackupStorageProvider: Sendable {
    var isICloudBacked: Bool { get }
    func write(_ data: Data) async throws
    func read() async throws -> Data
}

/// Stores `nottoday_backup.json` inside the user's Apple ID iCloud Drive ubiquity
/// container (`iCloud.com.nottoday.app/Documents/nottoday_backup.json`).
/// Survives app deletion and transfers across devices signed into the same Apple ID.
final class ICloudUbiquityBackupProvider: BackupStorageProvider, @unchecked Sendable {
    static let containerID = "iCloud.com.nottoday.app"
    static let filename = "nottoday_backup.json"

    private let fileManager: FileManager
    private let fallbackDirectory: URL

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        self.fallbackDirectory = appSupport.appendingPathComponent("NotTodayBackup", isDirectory: true)
    }

    private func ubiquityDocumentsURL() -> URL? {
        guard fileManager.ubiquityIdentityToken != nil else { return nil }
        let root = fileManager.url(forUbiquityContainerIdentifier: Self.containerID)
            ?? fileManager.url(forUbiquityContainerIdentifier: nil)
        return root?.appendingPathComponent("Documents", isDirectory: true)
    }

    var isICloudBacked: Bool {
        ubiquityDocumentsURL() != nil
    }

    private func targetFileURL() -> URL {
        let dir = ubiquityDocumentsURL() ?? fallbackDirectory
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir.appendingPathComponent(Self.filename)
    }

    func write(_ data: Data) async throws {
        let url = targetFileURL()
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            DispatchQueue.global(qos: .userInitiated).async {
                var coordinatorError: NSError?
                var writeError: Error?
                let coordinator = NSFileCoordinator()
                coordinator.coordinate(writingItemAt: url, options: .forReplacing, error: &coordinatorError) { coordinatedURL in
                    do {
                        try data.write(to: coordinatedURL, options: .atomic)
                    } catch {
                        writeError = error
                    }
                }
                if let err = writeError ?? coordinatorError {
                    continuation.resume(throwing: BackupError.writeFailed(err.localizedDescription))
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    func read() async throws -> Data {
        let url = targetFileURL()
        let isCloud = isICloudBacked

        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Data, Error>) in
            DispatchQueue.global(qos: .userInitiated).async {
                let fm = FileManager.default
                if isCloud {
                    // Trigger iCloud Drive download if the file resides in the cloud after reinstall/new phone
                    try? fm.startDownloadingUbiquitousItem(at: url)
                    // Briefly wait up to 4 seconds for ubiquitous item availability if it is still downloading
                    let deadline = Date().addingTimeInterval(4.0)
                    while !fm.fileExists(atPath: url.path) && Date() < deadline {
                        Thread.sleep(forTimeInterval: 0.2)
                    }
                }

                guard fm.fileExists(atPath: url.path) else {
                    continuation.resume(throwing: BackupError.noBackupFound)
                    return
                }

                var coordinatorError: NSError?
                var readData: Data?
                var readError: Error?
                let coordinator = NSFileCoordinator()
                coordinator.coordinate(readingItemAt: url, options: [], error: &coordinatorError) { coordinatedURL in
                    do {
                        readData = try Data(contentsOf: coordinatedURL)
                    } catch {
                        readError = error
                    }
                }

                if let data = readData {
                    continuation.resume(returning: data)
                } else if let err = readError ?? coordinatorError {
                    continuation.resume(throwing: BackupError.readFailed(err.localizedDescription))
                } else {
                    continuation.resume(throwing: BackupError.noBackupFound)
                }
            }
        }
    }
}

// MARK: - Backup Service

@Observable
@MainActor
final class ICloudBackupService {
    private static let lastBackupKey = "NotToday.ICloud.LastBackupDate"

    private(set) var lastBackupDate: Date?
    private(set) var isBusy = false
    private let provider: BackupStorageProvider
    private let userDefaults: UserDefaults

    var isUsingICloud: Bool {
        provider.isICloudBacked
    }

    init(
        provider: BackupStorageProvider = ICloudUbiquityBackupProvider(),
        userDefaults: UserDefaults = .standard
    ) {
        self.provider = provider
        self.userDefaults = userDefaults
        self.lastBackupDate = userDefaults.object(forKey: Self.lastBackupKey) as? Date
    }

    func backup(modelContext: ModelContext, mainCurrency: Currency) async throws -> Date {
        isBusy = true
        defer { isBusy = false }

        let goalDescriptor = FetchDescriptor<SavingsGoal>(sortBy: [SortDescriptor(\.sortOrder)])
        let goals = try modelContext.fetch(goalDescriptor)

        let depositDescriptor = FetchDescriptor<DepositLog>(sortBy: [SortDescriptor(\.timestamp)])
        let deposits = try modelContext.fetch(depositDescriptor)

        let now = Date()
        let snapshot = BackupSnapshot(
            schemaVersion: 1,
            exportedAt: now,
            mainCurrencyCode: mainCurrency.rawValue,
            goals: goals.map { goal in
                GoalBackupDTO(
                    id: goal.id,
                    name: goal.name,
                    emoji: goal.emoji,
                    targetAmountUSD: goal.targetAmountUSD,
                    savedAmountUSD: goal.savedAmountUSD,
                    originalCurrencyCode: goal.originalCurrencyCode,
                    originalTargetAmount: goal.originalTargetAmount,
                    photoFilename: goal.photoFilename,
                    photoBase64: PhotoStorageService.encodeBase64(filename: goal.photoFilename),
                    createdAt: goal.createdAt,
                    sortOrder: goal.sortOrder
                )
            },
            deposits: deposits.map { log in
                DepositBackupDTO(
                    id: log.id,
                    goalId: log.goal?.id,
                    amountUSD: log.amountUSD,
                    loggedAmountInUserCurrency: log.loggedAmountInUserCurrency,
                    currencyCode: log.currencyCode,
                    timestamp: log.timestamp,
                    goalNameSnapshot: log.goalNameSnapshot,
                    goalEmojiSnapshot: log.goalEmojiSnapshot
                )
            }
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(snapshot)
        try await provider.write(data)

        self.lastBackupDate = now
        userDefaults.set(now, forKey: Self.lastBackupKey)
        return now
    }

    func retrieve(into modelContext: ModelContext) async throws -> RestoreSummary {
        isBusy = true
        defer { isBusy = false }

        let data = try await provider.read()
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let snapshot: BackupSnapshot
        do {
            snapshot = try decoder.decode(BackupSnapshot.self, from: data)
        } catch {
            throw BackupError.corruptedBackup
        }

        // Clear existing records cleanly before restoring snapshot
        let existingLogs = try modelContext.fetch(FetchDescriptor<DepositLog>())
        for log in existingLogs {
            modelContext.delete(log)
        }
        let existingGoals = try modelContext.fetch(FetchDescriptor<SavingsGoal>())
        for goal in existingGoals {
            PhotoStorageService.deleteImage(filename: goal.photoFilename)
            modelContext.delete(goal)
        }

        var goalMap: [UUID: SavingsGoal] = [:]
        for dto in snapshot.goals {
            let restoredFilename = PhotoStorageService.decodeBase64(
                dto.photoBase64,
                preferredFilename: dto.photoFilename
            )
            let goal = SavingsGoal(
                id: dto.id,
                name: dto.name,
                emoji: dto.emoji,
                targetAmountUSD: dto.targetAmountUSD,
                savedAmountUSD: dto.savedAmountUSD,
                originalCurrencyCode: dto.originalCurrencyCode,
                originalTargetAmount: dto.originalTargetAmount,
                photoFilename: restoredFilename,
                createdAt: dto.createdAt,
                sortOrder: dto.sortOrder
            )
            modelContext.insert(goal)
            goalMap[dto.id] = goal
        }

        for dto in snapshot.deposits {
            let parentGoal = dto.goalId.flatMap { goalMap[$0] }
            let log = DepositLog(
                id: dto.id,
                amountUSD: dto.amountUSD,
                loggedAmountInUserCurrency: dto.loggedAmountInUserCurrency,
                currencyCode: dto.currencyCode,
                timestamp: dto.timestamp,
                goalNameSnapshot: dto.goalNameSnapshot,
                goalEmojiSnapshot: dto.goalEmojiSnapshot,
                goal: parentGoal
            )
            modelContext.insert(log)
        }

        try modelContext.save()

        return RestoreSummary(
            goalsRestored: snapshot.goals.count,
            depositsRestored: snapshot.deposits.count,
            mainCurrencyCode: snapshot.mainCurrencyCode,
            exportedAt: snapshot.exportedAt
        )
    }
}
