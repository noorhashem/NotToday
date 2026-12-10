import XCTest
@testable import NotToday

@MainActor
final class ExchangeRateServiceTests: XCTestCase {
    func testFallbackConversionMatchesDesignExample() {
        let suiteName = "NotToday.FXTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let service = ExchangeRateService(userDefaults: defaults)
        // 1,000 EUR -> 1,080 USD per Figma Add Savings Goal spec
        let converted = service.convert(1000, from: .eur, to: .usd)
        XCTAssertEqual(converted, 1080, accuracy: 0.01)

        let identity = service.convert(250, from: .gbp, to: .gbp)
        XCTAssertEqual(identity, 250, accuracy: 0.0001)

        // Cross-currency round trip JPY -> EUR -> JPY
        let eur = service.convert(15000, from: .jpy, to: .eur)
        let backToJPY = service.convert(eur, from: .eur, to: .jpy)
        XCTAssertEqual(backToJPY, 15000, accuracy: 0.01)
    }

    func testMiddleEasternEuropeanAndAsianConversions() {
        let suiteName = "NotToday.GlobalFXTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let service = ExchangeRateService(userDefaults: defaults)

        // Egyptian Pound (EGP) <-> USD & EUR
        let egpFrom100USD = service.convert(100, from: .usd, to: .egp)
        XCTAssertEqual(egpFrom100USD, 4950, accuracy: 0.01)
        let usdFromEgp = service.convert(egpFrom100USD, from: .egp, to: .usd)
        XCTAssertEqual(usdFromEgp, 100, accuracy: 0.01)

        // Middle East (SAR <-> AED), Europe (PLN <-> SEK), Asia (INR <-> SGD)
        let aed = service.convert(1000, from: .sar, to: .aed)
        XCTAssertGreaterThan(aed, 900)
        XCTAssertEqual(service.convert(aed, from: .aed, to: .sar), 1000, accuracy: 0.01)

        let sek = service.convert(400, from: .pln, to: .sek)
        XCTAssertEqual(service.convert(sek, from: .sek, to: .pln), 400, accuracy: 0.01)

        let sgd = service.convert(8450, from: .inr, to: .sgd)
        XCTAssertEqual(service.convert(sgd, from: .sgd, to: .inr), 8450, accuracy: 0.01)

        // Verify every Currency case has a valid positive fallback rate
        for currency in Currency.allCases {
            XCTAssertGreaterThan(service.rate(from: .usd, to: currency), 0, "Missing rate for \(currency.rawValue)")
        }

        // Verify high-denomination rate summary keeps meaningful precision
        let egpToUsdSummary = service.formattedRateSummary(from: .egp, to: .usd)
        XCTAssertEqual(egpToUsdSummary, "1 EGP = 0.0202 USD")
    }

    func testCurrencyFormattingOmitsTrailingZeros() {
        XCTAssertEqual(Currency.usd.format(1240), "$1,240")
        XCTAssertEqual(Currency.usd.format(35.5), "$35.50")
        XCTAssertEqual(Currency.egp.format(2500), "E£2,500")
        XCTAssertEqual(Currency.egp.format(125.75), "E£125.75")
        XCTAssertEqual(Currency.sar.format(500), "SAR 500")
        XCTAssertEqual(Currency.eur.format(380), "€380")
        XCTAssertEqual(Currency.jpy.format(18500), "¥18,500")
        XCTAssertEqual(Currency.krw.format(50000.4), "₩50,000")
    }
}
