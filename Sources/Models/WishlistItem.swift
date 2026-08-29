// WishlistItem — the core domain model for BundleWish.
// One product the user is thinking about buying. Not a transaction, not a
// receipt — a *thought* about a thing they might want.

import Foundation

enum PriceCycle: String, Codable, CaseIterable, Identifiable {
    case daily, weekly, monthly, quarterly, yearly
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .daily: return "Daily"
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .quarterly: return "Quarterly"
        case .yearly: return "Yearly"
        }
    }
    /// Approximate month factor for "burn rate" math
    var monthlyFactor: Double {
        switch self {
        case .daily:    return 30.0
        case .weekly:   return 4.345
        case .monthly:  return 1.0
        case .quarterly: return 1.0 / 3.0
        case .yearly:   return 1.0 / 12.0
        }
    }
}

enum ItemCategory: String, Codable, CaseIterable, Identifiable {
    case electronics, home, fashion, books, gift, other
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .electronics: return "Electronics"
        case .home:        return "Home"
        case .fashion:     return "Fashion"
        case .books:       return "Books"
        case .gift:        return "Gift"
        case .other:       return "Other"
        }
    }
}

enum DecisionVerdict: String, Codable {
    case buy   // current <= 90d_avg - 1 stddev, or <= user threshold
    case wait  // 90d_avg +/- 1 stddev
    case skip  // current >= 90d_avg + 1 stddev, or recently rose
}

/// A single price observation. We store these so we can render the sparkline.
struct PricePoint: Codable, Hashable {
    let date: Date
    let price: Decimal
}

/// Source/store for the item (Amazon / eBay / Etsy / Other / custom).
struct ItemSource: Codable, Hashable {
    let name: String
    let isCustom: Bool
    static let amazon = ItemSource(name: "Amazon", isCustom: false)
    static let ebay   = ItemSource(name: "eBay",   isCustom: false)
    static let etsy   = ItemSource(name: "Etsy",   isCustom: false)
    static let other  = ItemSource(name: "Other",  isCustom: false)
    static let presets: [ItemSource] = [.amazon, .ebay, .etsy, .other]
    static func custom(_ name: String) -> ItemSource { .init(name: name, isCustom: true) }
}

struct WishlistItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var url: String?
    var imageURL: String?
    /// Current known price (user-updated or fetched)
    var currentPrice: Decimal
    /// Optional subscription/recurring cost (nil = one-time purchase)
    var recurringPrice: Decimal?
    var recurringCycle: PriceCycle?
    /// Optional user-set threshold: alert when current <= threshold
    var alertThreshold: Decimal?
    var category: ItemCategory
    var source: ItemSource
    /// One-line "why I want this" memo — the journal entry
    var memo: String
    /// Whether this is a gift (and for whom)
    var isGift: Bool
    var giftRecipient: String?
    /// Whether the user has bought it
    var purchased: Bool
    /// Price history (sorted ascending by date)
    var priceHistory: [PricePoint]
    let createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        url: String? = nil,
        imageURL: String? = nil,
        currentPrice: Decimal,
        recurringPrice: Decimal? = nil,
        recurringCycle: PriceCycle? = nil,
        alertThreshold: Decimal? = nil,
        category: ItemCategory = .other,
        source: ItemSource = .other,
        memo: String = "",
        isGift: Bool = false,
        giftRecipient: String? = nil,
        purchased: Bool = false,
        priceHistory: [PricePoint] = [],
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.url = url
        self.imageURL = imageURL
        self.currentPrice = currentPrice
        self.recurringPrice = recurringPrice
        self.recurringCycle = recurringCycle
        self.alertThreshold = alertThreshold
        self.category = category
        self.source = source
        self.memo = memo
        self.isGift = isGift
        self.giftRecipient = giftRecipient
        self.purchased = purchased
        self.priceHistory = priceHistory
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Pure math extensions (testable, no UI)

extension Array where Element == PricePoint {
    /// Mean of all prices; nil if empty
    var averagePrice: Decimal? {
        guard !isEmpty else { return nil }
        let total = reduce(Decimal(0)) { $0 + $1.price }
        return total / Decimal(count)
    }

    /// Population standard deviation; nil if fewer than 2 points
    var standardDeviation: Decimal? {
        guard count >= 2, let mean = averagePrice else { return nil }
        let sumSquares = reduce(Decimal(0)) { acc, p in
            let diff = p.price - mean
            return acc + (diff * diff)
        }
        let variance = sumSquares / Decimal(count)
        // Decimal doesn't have sqrt — we convert to Double for that one op
        let v = NSDecimalNumber(decimal: variance).doubleValue
        return Decimal(sqrt(v))
    }

    /// The most recent price point
    var latest: PricePoint? { last }
}

extension WishlistItem {
    /// "Deal score" — lower (more negative) is a better deal.
    /// 0.0  = at 90d average
    /// -1.0 = one stddev below average (great deal)
    /// +1.0 = one stddev above average (skip)
    /// Returns 0.0 (at average) when there is no price variation
    /// (fewer than 2 points or all prices equal). Returns nil only
    /// when there is no price history at all.
    func dealScore() -> Double? {
        guard let avg = priceHistory.averagePrice else { return nil }
        guard let std = priceHistory.standardDeviation, std > 0 else {
            // No variation — current price is the average
            return 0.0
        }
        let avgD = NSDecimalNumber(decimal: avg).doubleValue
        let stdD = NSDecimalNumber(decimal: std).doubleValue
        let curD = NSDecimalNumber(decimal: currentPrice).doubleValue
        return (curD - avgD) / stdD
    }

    /// Decision verdict based on deal score, threshold, and trend
    func verdict() -> DecisionVerdict {
        // User-set threshold takes precedence
        if let threshold = alertThreshold, currentPrice <= threshold {
            return .buy
        }
        guard let score = dealScore() else { return .wait }
        if score <= -1.0 { return .buy }
        if score >= 1.0  { return .skip }
        return .wait
    }

    /// Convert recurring cost to monthly burn amount
    func monthlyBurn() -> Decimal {
        guard let p = recurringPrice, let c = recurringCycle else { return 0 }
        return p * Decimal(c.monthlyFactor)
    }
}

// MARK: - ItemStore (in-memory + JSON persistence, no SwiftData dependency)

/// In-memory store with JSON export/import. No SwiftData because we want
/// full control over migration, JSON round-trip, and zero schema surprises.
final class ItemStore: ObservableObject {
    @Published private(set) var items: [WishlistItem] = []

    init(items: [WishlistItem] = []) {
        self.items = items
    }

    func add(_ item: WishlistItem) {
        items.append(item)
    }

    func update(_ item: WishlistItem) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        var copy = item
        copy.updatedAt = .now
        items[idx] = copy
    }

    func remove(id: UUID) {
        items.removeAll { $0.id == id }
    }

    func item(id: UUID) -> WishlistItem? {
        items.first(where: { $0.id == id })
    }

    /// Total monthly burn from recurring items only
    var totalMonthlyBurn: Decimal {
        items.filter { !$0.purchased }.reduce(Decimal(0)) { $0 + $1.monthlyBurn() }
    }

    /// Active (non-purchased) items
    var active: [WishlistItem] { items.filter { !$0.purchased } }

    /// Gift items
    var gifts: [WishlistItem] { items.filter { $0.isGift && !$0.purchased } }

    /// Items currently below their alert threshold — for the Decision Card widget
    var itemsBelowThreshold: [WishlistItem] {
        active.filter {
            guard let t = $0.alertThreshold else { return false }
            return $0.currentPrice <= t
        }
    }

    /// The single most-urgent item for the Decision Card widget
    var mostUrgent: WishlistItem? {
        // Priority: below threshold (buy) > best deal score > most recent
        if let below = itemsBelowThreshold.first { return below }
        let scored = active.compactMap { item -> (WishlistItem, Double)? in
            guard let s = item.dealScore() else { return nil }
            return (item, s)
        }
        if let best = scored.min(by: { $0.1 < $1.1 }) { return best.0 }
        return active.sorted(by: { $0.updatedAt > $1.updatedAt }).first
    }

    // MARK: - JSON export/import

    func toJSON() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(items)
    }

    func fromJSON(_ data: Data) throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        items = try decoder.decode([WishlistItem].self, from: data)
    }
}
