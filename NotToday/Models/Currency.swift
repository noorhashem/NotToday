import Foundation

enum Currency: String, Codable, CaseIterable, Identifiable, Sendable {
    // Americas & Oceania
    case usd = "USD"
    case cad = "CAD"
    case aud = "AUD"

    // Middle East & North Africa
    case egp = "EGP"
    case sar = "SAR"
    case aed = "AED"
    case qar = "QAR"
    case kwd = "KWD"
    case bhd = "BHD"
    case omr = "OMR"
    case jod = "JOD"
    case mad = "MAD"

    // Europe
    case eur = "EUR"
    case gbp = "GBP"
    case chf = "CHF"
    case tryCurrency = "TRY"
    case sek = "SEK"
    case nok = "NOK"
    case dkk = "DKK"
    case pln = "PLN"
    case czk = "CZK"

    // Asia
    case jpy = "JPY"
    case cny = "CNY"
    case inr = "INR"
    case krw = "KRW"
    case sgd = "SGD"
    case hkd = "HKD"
    case twd = "TWD"
    case myr = "MYR"
    case thb = "THB"
    case idr = "IDR"
    case php = "PHP"
    case pkr = "PKR"

    enum Region: String, CaseIterable, Identifiable, Sendable {
        case middleEast = "Middle East & North Africa"
        case europe = "Europe"
        case asia = "Asia"
        case americasOceania = "Americas & Oceania"

        var id: String { rawValue }

        var currencies: [Currency] {
            Currency.allCases.filter { $0.region == self }
        }
    }

    var id: String { rawValue }

    var region: Region {
        switch self {
        case .egp, .sar, .aed, .qar, .kwd, .bhd, .omr, .jod, .mad:
            return .middleEast
        case .eur, .gbp, .chf, .tryCurrency, .sek, .nok, .dkk, .pln, .czk:
            return .europe
        case .jpy, .cny, .inr, .krw, .sgd, .hkd, .twd, .myr, .thb, .idr, .php, .pkr:
            return .asia
        case .usd, .cad, .aud:
            return .americasOceania
        }
    }

    var currencyName: String {
        switch self {
        case .usd: return "US Dollar"
        case .cad: return "Canadian Dollar"
        case .aud: return "Australian Dollar"
        case .egp: return "Egyptian Pound"
        case .sar: return "Saudi Riyal"
        case .aed: return "UAE Dirham"
        case .qar: return "Qatari Riyal"
        case .kwd: return "Kuwaiti Dinar"
        case .bhd: return "Bahraini Dinar"
        case .omr: return "Omani Rial"
        case .jod: return "Jordanian Dinar"
        case .mad: return "Moroccan Dirham"
        case .eur: return "Euro"
        case .gbp: return "British Pound"
        case .chf: return "Swiss Franc"
        case .tryCurrency: return "Turkish Lira"
        case .sek: return "Swedish Krona"
        case .nok: return "Norwegian Krone"
        case .dkk: return "Danish Krone"
        case .pln: return "Polish Złoty"
        case .czk: return "Czech Koruna"
        case .jpy: return "Japanese Yen"
        case .cny: return "Chinese Yuan"
        case .inr: return "Indian Rupee"
        case .krw: return "South Korean Won"
        case .sgd: return "Singapore Dollar"
        case .hkd: return "Hong Kong Dollar"
        case .twd: return "New Taiwan Dollar"
        case .myr: return "Malaysian Ringgit"
        case .thb: return "Thai Baht"
        case .idr: return "Indonesian Rupiah"
        case .php: return "Philippine Peso"
        case .pkr: return "Pakistani Rupee"
        }
    }

    var symbol: String {
        switch self {
        case .usd: return "$"
        case .cad: return "CA$"
        case .aud: return "A$"
        case .egp: return "E£"
        case .sar: return "SAR "
        case .aed: return "AED "
        case .qar: return "QAR "
        case .kwd: return "KD "
        case .bhd: return "BD "
        case .omr: return "OMR "
        case .jod: return "JD "
        case .mad: return "MAD "
        case .eur: return "€"
        case .gbp: return "£"
        case .chf: return "CHF "
        case .tryCurrency: return "₺"
        case .sek, .nok, .dkk: return "kr "
        case .pln: return "zł "
        case .czk: return "Kč "
        case .jpy: return "¥"
        case .cny: return "CN¥"
        case .inr: return "₹"
        case .krw: return "₩"
        case .sgd: return "S$"
        case .hkd: return "HK$"
        case .twd: return "NT$"
        case .myr: return "RM"
        case .thb: return "฿"
        case .idr: return "Rp "
        case .php: return "₱"
        case .pkr: return "Rs "
        }
    }

    private var trimmedSymbol: String {
        symbol.trimmingCharacters(in: .whitespaces)
    }

    var shortLabel: String {
        if trimmedSymbol == rawValue {
            return rawValue
        }
        return "\(rawValue) \(trimmedSymbol)"
    }

    var displayLabel: String {
        if trimmedSymbol == rawValue {
            return rawValue
        }
        return "\(rawValue) (\(trimmedSymbol))"
    }

    var menuLabel: String {
        "\(displayLabel) · \(currencyName)"
    }

    var usesDecimals: Bool {
        switch self {
        case .jpy, .krw, .idr:
            return false
        default:
            return true
        }
    }

    /// Formats amounts cleanly without trailing `.00` clutter on whole values
    /// (e.g. `$1,240`, `$35.50`, `E£2,500`, `¥18,500`).
    func format(_ amount: Double) -> String {
        let absAmount = abs(amount)
        let sign = amount < 0 ? "-" : ""

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")
        formatter.usesGroupingSeparator = true
        formatter.groupingSeparator = ","
        formatter.groupingSize = 3
        formatter.decimalSeparator = "."

        if !usesDecimals {
            formatter.maximumFractionDigits = 0
            formatter.minimumFractionDigits = 0
            let rounded = absAmount.rounded()
            let formatted = formatter.string(from: NSNumber(value: rounded)) ?? "\(Int(rounded))"
            return "\(sign)\(symbol)\(formatted)"
        }

        let isNearlyWhole = abs(absAmount - absAmount.rounded()) < 0.005
        if isNearlyWhole {
            formatter.maximumFractionDigits = 0
            formatter.minimumFractionDigits = 0
            let formatted = formatter.string(from: NSNumber(value: absAmount.rounded())) ?? "\(Int(absAmount.rounded()))"
            return "\(sign)\(symbol)\(formatted)"
        } else {
            formatter.maximumFractionDigits = 2
            formatter.minimumFractionDigits = 2
            let formatted = formatter.string(from: NSNumber(value: absAmount)) ?? String(format: "%.2f", absAmount)
            return "\(sign)\(symbol)\(formatted)"
        }
    }
}

/// Validates and parses user-entered numeric Double amounts.
enum AmountInputValidator {
    /// Filters raw text input so only digits and at most one decimal separator remain.
    static func sanitize(_ raw: String, allowDecimals: Bool = true) -> String {
        var result = ""
        var hasDecimal = false
        for char in raw {
            if char.isWholeNumber {
                result.append(char)
            } else if allowDecimals && (char == "." || char == ",") && !hasDecimal {
                if result.isEmpty {
                    result.append("0")
                }
                result.append(".")
                hasDecimal = true
            }
        }
        return result
    }

    static func parsePositiveDouble(_ text: String) -> Double? {
        let normalized = text.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespacesAndNewlines)
        guard let value = Double(normalized), value.isFinite, value > 0 else {
            return nil
        }
        return value
    }
}
