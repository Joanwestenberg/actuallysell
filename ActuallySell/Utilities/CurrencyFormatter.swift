import Foundation

struct CurrencyFormat {
    static let shared = CurrencyFormat()

    private let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = "USD"
        f.maximumFractionDigits = 0
        return f
    }()

    func format(_ value: Decimal, currencyCode: String = "USD") -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = currencyCode
        f.maximumFractionDigits = 0
        return f.string(from: value as NSDecimalNumber) ?? "$0"
    }

    func formatCompact(_ value: Decimal) -> String {
        let doubleValue = NSDecimalNumber(decimal: value).doubleValue
        if doubleValue >= 1_000_000 {
            return String(format: "$%.1fM", doubleValue / 1_000_000)
        } else if doubleValue >= 1_000 {
            return String(format: "$%.0fk", doubleValue / 1_000)
        }
        return format(value)
    }
}
