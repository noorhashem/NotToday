import Foundation
import Observation
import SwiftUI

@Observable
@MainActor
final class AppState {
    enum Tab: Hashable {
        case home
        case calendar
    }

    var selectedTab: Tab = .home
    var isShowingSplash: Bool = true

    var mainCurrencyCode: String {
        didSet {
            UserDefaults.standard.set(mainCurrencyCode, forKey: Self.mainCurrencyKey)
        }
    }

    var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(isDarkMode, forKey: Self.darkModeKey)
        }
    }

    var mainCurrency: Currency {
        get { Currency(rawValue: mainCurrencyCode) ?? .usd }
        set { mainCurrencyCode = newValue.rawValue }
    }

    let exchangeRateService: ExchangeRateService
    let backupService: ICloudBackupService

    private static let mainCurrencyKey = "NotToday.MainCurrencyCode"
    private static let darkModeKey = "NotToday.IsDarkMode"

    init(
        exchangeRateService: ExchangeRateService = ExchangeRateService(),
        backupService: ICloudBackupService = ICloudBackupService()
    ) {
        self.mainCurrencyCode = UserDefaults.standard.string(forKey: Self.mainCurrencyKey) ?? Currency.usd.rawValue
        self.isDarkMode = UserDefaults.standard.bool(forKey: Self.darkModeKey)
        self.exchangeRateService = exchangeRateService
        self.backupService = backupService
    }
}
