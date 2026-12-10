import Foundation
import SwiftData

@Model
final class SavingsGoal {
    @Attribute(.unique) var id: UUID
    var name: String
    var emoji: String
    var targetAmountUSD: Double
    var savedAmountUSD: Double
    var originalCurrencyCode: String
    var originalTargetAmount: Double
    var photoFilename: String?
    var createdAt: Date
    var sortOrder: Int

    @Relationship(deleteRule: .cascade, inverse: \DepositLog.goal)
    var deposits: [DepositLog] = []

    init(
        id: UUID = UUID(),
        name: String,
        emoji: String,
        targetAmountUSD: Double,
        savedAmountUSD: Double = 0,
        originalCurrencyCode: String = Currency.usd.rawValue,
        originalTargetAmount: Double? = nil,
        photoFilename: String? = nil,
        createdAt: Date = Date(),
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.targetAmountUSD = max(targetAmountUSD, 0.01)
        self.savedAmountUSD = max(savedAmountUSD, 0)
        self.originalCurrencyCode = originalCurrencyCode
        self.originalTargetAmount = originalTargetAmount ?? targetAmountUSD
        self.photoFilename = photoFilename
        self.createdAt = createdAt
        self.sortOrder = sortOrder
    }

    var progress: Double {
        guard targetAmountUSD > 0 else { return 0 }
        return min(max(savedAmountUSD / targetAmountUSD, 0), 1.0)
    }

    var progressPercentage: Int {
        Int((progress * 100).rounded())
    }

    var isReached: Bool {
        targetAmountUSD > 0 && savedAmountUSD >= targetAmountUSD
    }

    /// Applies a deposit (positive) or removal (negative) in canonical USD,
    /// clamping savedAmountUSD at 0, creating a DepositLog, and detecting whether
    /// this operation just crossed the 100% completion threshold.
    @discardableResult
    func applyDelta(
        amountUSD deltaUSD: Double,
        userAmount: Double,
        currency: Currency,
        at date: Date = Date()
    ) -> (log: DepositLog?, didJustReachGoal: Bool) {
        let wasReached = isReached
        let previousSaved = savedAmountUSD
        let nextSaved = max(0, previousSaved + deltaUSD)
        let actualDeltaUSD = nextSaved - previousSaved

        guard abs(actualDeltaUSD) > 0.0001 else {
            return (nil, false)
        }

        savedAmountUSD = nextSaved

        let ratio = abs(deltaUSD) > 0 ? actualDeltaUSD / deltaUSD : 1.0
        let actualUserAmount = userAmount * ratio
        let signedUserAmount = actualDeltaUSD >= 0 ? abs(actualUserAmount) : -abs(actualUserAmount)

        let log = DepositLog(
            amountUSD: actualDeltaUSD,
            loggedAmountInUserCurrency: signedUserAmount,
            currencyCode: currency.rawValue,
            timestamp: date,
            goalNameSnapshot: name,
            goalEmojiSnapshot: emoji,
            goal: self
        )
        deposits.append(log)

        let didJustReach = !wasReached && isReached && actualDeltaUSD > 0
        return (log, didJustReach)
    }
}
