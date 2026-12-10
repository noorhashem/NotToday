import Foundation
import Observation

@Observable
@MainActor
final class ExchangeRateService {
    private static let cacheRatesKey = "NotToday.ExchangeRates.Rates"
    private static let cacheTimestampKey = "NotToday.ExchangeRates.Timestamp"
    private static let cacheTTL: TimeInterval = 24 * 60 * 60
    private static let endpointURL = URL(string: "https://open.er-api.com/v6/latest/USD")!

    /// Offline fallback rates relative to 1.0 USD across Americas, Middle East, Europe, and Asia.
    static let fallbackRatesFromUSD: [String: Double] = [
        // Americas & Oceania
        Currency.usd.rawValue: 1.0,
        Currency.cad.rawValue: 1.36,
        Currency.aud.rawValue: 1.53,
        // Middle East & North Africa
        Currency.egp.rawValue: 49.50,
        Currency.sar.rawValue: 3.75,
        Currency.aed.rawValue: 3.6725,
        Currency.qar.rawValue: 3.64,
        Currency.kwd.rawValue: 0.307,
        Currency.bhd.rawValue: 0.376,
        Currency.omr.rawValue: 0.385,
        Currency.jod.rawValue: 0.709,
        Currency.mad.rawValue: 10.0,
        // Europe
        Currency.eur.rawValue: 1.0 / 1.08,
        Currency.gbp.rawValue: 1.0 / 1.27,
        Currency.chf.rawValue: 0.88,
        Currency.tryCurrency.rawValue: 34.50,
        Currency.sek.rawValue: 10.80,
        Currency.nok.rawValue: 11.00,
        Currency.dkk.rawValue: 6.90,
        Currency.pln.rawValue: 4.00,
        Currency.czk.rawValue: 23.50,
        // Asia
        Currency.jpy.rawValue: 150.0,
        Currency.cny.rawValue: 7.24,
        Currency.inr.rawValue: 84.50,
        Currency.krw.rawValue: 1400.0,
        Currency.sgd.rawValue: 1.34,
        Currency.hkd.rawValue: 7.78,
        Currency.twd.rawValue: 32.50,
        Currency.myr.rawValue: 4.45,
        Currency.thb.rawValue: 34.50,
        Currency.idr.rawValue: 15850.0,
        Currency.php.rawValue: 58.50,
        Currency.pkr.rawValue: 278.0
    ]

    private(set) var ratesFromUSD: [String: Double]
    private(set) var lastUpdated: Date?
    private(set) var isRefreshing = false

    private let userDefaults: UserDefaults
    private let session: URLSession

    init(userDefaults: UserDefaults = .standard, session: URLSession = .shared) {
        self.userDefaults = userDefaults
        self.session = session

        if let cached = userDefaults.dictionary(forKey: Self.cacheRatesKey) as? [String: Double],
           !cached.isEmpty {
            var merged = Self.fallbackRatesFromUSD
            for (k, v) in cached where v > 0 {
                merged[k] = v
            }
            self.ratesFromUSD = merged
        } else {
            self.ratesFromUSD = Self.fallbackRatesFromUSD
        }

        if let timestamp = userDefaults.object(forKey: Self.cacheTimestampKey) as? Date {
            self.lastUpdated = timestamp
        }
    }

    func refreshRatesIfNeeded(force: Bool = false) async {
        if !force, let lastUpdated, Date().timeIntervalSince(lastUpdated) < Self.cacheTTL {
            return
        }
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        do {
            var request = URLRequest(url: Self.endpointURL)
            request.timeoutInterval = 8
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                return
            }
            let decoded = try JSONDecoder().decode(ExchangeRateAPIResponse.self, from: data)
            guard decoded.result == "success" else { return }

            var updated = Self.fallbackRatesFromUSD
            for currency in Currency.allCases {
                if let rate = decoded.rates[currency.rawValue], rate > 0 {
                    updated[currency.rawValue] = rate
                }
            }
            updated[Currency.usd.rawValue] = 1.0
            self.ratesFromUSD = updated
            let now = Date()
            self.lastUpdated = now
            userDefaults.set(updated, forKey: Self.cacheRatesKey)
            userDefaults.set(now, forKey: Self.cacheTimestampKey)
        } catch {
            // Silently retain cached or fallback rates when offline
        }
    }

    func convert(_ amount: Double, from source: Currency, to target: Currency) -> Double {
        if source == target { return amount }
        return amount * rate(from: source, to: target)
    }

    func rate(from source: Currency, to target: Currency) -> Double {
        if source == target { return 1.0 }
        let sourcePerUSD = ratesFromUSD[source.rawValue] ?? Self.fallbackRatesFromUSD[source.rawValue] ?? 1.0
        let targetPerUSD = ratesFromUSD[target.rawValue] ?? Self.fallbackRatesFromUSD[target.rawValue] ?? 1.0
        guard sourcePerUSD > 0 else { return 1.0 }
        return targetPerUSD / sourcePerUSD
    }

    /// Formats `1 SOURCE = X TARGET` cleanly across both high-value (KWD, GBP)
    /// and high-denomination (EGP, JPY, KRW, IDR) currencies.
    func formattedRateSummary(from source: Currency, to target: Currency) -> String {
        let value = rate(from: source, to: target)
        let formatted: String
        if value >= 0.1 {
            formatted = String(format: "%.2f", value)
        } else if value >= 0.001 {
            formatted = String(format: "%.4f", value)
        } else {
            formatted = String(format: "%.6f", value)
        }
        return "1 \(source.rawValue) = \(formatted) \(target.rawValue)"
    }

    func toUSD(_ amount: Double, from source: Currency) -> Double {
        convert(amount, from: source, to: .usd)
    }

    func fromUSD(_ amountUSD: Double, to target: Currency) -> Double {
        convert(amountUSD, from: .usd, to: target)
    }
}

private struct ExchangeRateAPIResponse: Decodable {
    let result: String
    let rates: [String: Double]
}
