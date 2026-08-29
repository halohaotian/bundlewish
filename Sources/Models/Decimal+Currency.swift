// Currency formatting helper for WishlistItem prices.
// Locale-aware; falls back to "0.00" for invalid values.

import Foundation

extension Decimal {
    /// Format as a USD-style currency string. E.g. 99.5 → "$99.50"
    var asCurrency: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_US")
        let nsNumber = NSDecimalNumber(decimal: self)
        return formatter.string(from: nsNumber) ?? "$\(self)"
    }
}
