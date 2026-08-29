// WishlistItemTests — TDD unit tests for the core domain model.
// Following the principle: Red (write tests, watch them fail) → Green (impl) → Refactor.
// These tests cover: deal score math, verdict logic, monthly burn, store CRUD.

import XCTest
@testable import BundleWish

final class WishlistItemTests: XCTestCase {

    // MARK: - Price history math

    func test_priceHistory_average_empty_returns_nil() {
        let points: [PricePoint] = []
        XCTAssertNil(points.averagePrice)
    }

    func test_priceHistory_average_single_returns_that_price() {
        let now = Date()
        let points = [PricePoint(date: now, price: 99.99)]
        XCTAssertEqual(points.averagePrice, 99.99)
    }

    func test_priceHistory_average_multiple_returns_mean() {
        let now = Date()
        let points = [
            PricePoint(date: now, price: 100),
            PricePoint(date: now, price: 200),
            PricePoint(date: now, price: 300),
        ]
        XCTAssertEqual(points.averagePrice, 200)
    }

    func test_priceHistory_stddev_nil_for_fewer_than_2() {
        let points = [PricePoint(date: Date(), price: 100)]
        XCTAssertNil(points.standardDeviation)
    }

    func test_priceHistory_stddev_zero_for_identical_prices() {
        let now = Date()
        let points = (0..<5).map { _ in PricePoint(date: now, price: 50) }
        XCTAssertEqual(points.standardDeviation, 0)
    }

    // MARK: - Deal score

    func test_dealScore_nil_when_no_history() {
        let item = WishlistItem(title: "X", currentPrice: 100)
        XCTAssertNil(item.dealScore())
    }

    func test_dealScore_zero_when_at_average() {
        let now = Date()
        let item = WishlistItem(
            title: "X",
            currentPrice: 100,
            priceHistory: [
                PricePoint(date: now, price: 100),
                PricePoint(date: now, price: 100),
                PricePoint(date: now, price: 100),
            ]
        )
        XCTAssertEqual(item.dealScore() ?? .nan, 0.0, accuracy: 0.001)
    }

    func test_dealScore_negative_when_below_average() {
        let now = Date()
        let item = WishlistItem(
            title: "X",
            currentPrice: 80,
            priceHistory: [
                PricePoint(date: now, price: 90),
                PricePoint(date: now, price: 100),
                PricePoint(date: now, price: 110),
            ]
        )
        let score = item.dealScore() ?? 0
        XCTAssertLessThan(score, 0)
    }

    func test_dealScore_zero_when_no_price_variation() {
        // When all historical prices are identical, stddev = 0 and
        // we return 0.0 (deal is at average).
        let now = Date()
        let item = WishlistItem(
            title: "X",
            currentPrice: 50,  // below the constant history, but with no variation, score = 0
            priceHistory: [
                PricePoint(date: now, price: 100),
                PricePoint(date: now, price: 100),
                PricePoint(date: now, price: 100),
            ]
        )
        let score = item.dealScore()
        XCTAssertEqual(score ?? .nan, 0.0, accuracy: 0.001)
    }

    // MARK: - Verdict

    func test_verdict_buy_when_below_threshold() {
        let item = WishlistItem(
            title: "X",
            currentPrice: 50,
            alertThreshold: 100
        )
        XCTAssertEqual(item.verdict(), .buy)
    }

    func test_verdict_buy_when_score_below_minus_one() {
        let now = Date()
        // History has variation; current is well below average
        // avg=100, stddev≈8.16, current=50, score = (50-100)/8.16 ≈ -6.12 (well below -1)
        let item = WishlistItem(
            title: "X",
            currentPrice: 50,
            priceHistory: [
                PricePoint(date: now, price: 90),
                PricePoint(date: now, price: 100),
                PricePoint(date: now, price: 110),
            ]
        )
        XCTAssertEqual(item.verdict(), .buy)
    }

    func test_verdict_skip_when_score_above_plus_one() {
        let now = Date()
        // History has variation; current is well above average
        // avg=100, stddev≈8.16, current=200, score = (200-100)/8.16 ≈ +12.25 (well above +1)
        let item = WishlistItem(
            title: "X",
            currentPrice: 200,
            priceHistory: [
                PricePoint(date: now, price: 90),
                PricePoint(date: now, price: 100),
                PricePoint(date: now, price: 110),
            ]
        )
        XCTAssertEqual(item.verdict(), .skip)
    }

    func test_verdict_wait_when_in_normal_range() {
        let now = Date()
        let item = WishlistItem(
            title: "X",
            currentPrice: 100,
            priceHistory: [
                PricePoint(date: now, price: 90),
                PricePoint(date: now, price: 100),
                PricePoint(date: now, price: 110),
            ]
        )
        XCTAssertEqual(item.verdict(), .wait)
    }

    // MARK: - Monthly burn

    func test_monthlyBurn_zero_for_one_time_purchase() {
        let item = WishlistItem(title: "X", currentPrice: 100)
        XCTAssertEqual(item.monthlyBurn(), 0)
    }

    func test_monthlyBurn_daily_to_monthly() {
        let item = WishlistItem(
            title: "X",
            currentPrice: 1.00,
            recurringPrice: 1.00,
            recurringCycle: .daily
        )
        XCTAssertEqual(item.monthlyBurn(), 30.0)
    }

    func test_monthlyBurn_yearly_divided() {
        let item = WishlistItem(
            title: "X",
            currentPrice: 120.00,
            recurringPrice: 120.00,
            recurringCycle: .yearly
        )
        let expected = Decimal(string: "10.00")!
        let actual = item.monthlyBurn()
        // Allow tiny floating-point tolerance when Decimal converts from Double
        let diff = abs(NSDecimalNumber(decimal: actual - expected).doubleValue)
        XCTAssertLessThan(diff, 0.001, "Expected ~10.0, got \(actual)")
    }
}

// MARK: - ItemStoreTests

final class ItemStoreTests: XCTestCase {

    func test_store_initially_empty() {
        let store = ItemStore()
        XCTAssertEqual(store.items.count, 0)
    }

    func test_store_add_increases_count() {
        let store = ItemStore()
        store.add(WishlistItem(title: "A", currentPrice: 10))
        XCTAssertEqual(store.items.count, 1)
    }

    func test_store_remove_decreases_count() {
        let store = ItemStore()
        let item = WishlistItem(title: "A", currentPrice: 10)
        store.add(item)
        store.remove(id: item.id)
        XCTAssertEqual(store.items.count, 0)
    }

    func test_store_update_replaces_item() {
        let store = ItemStore()
        var item = WishlistItem(title: "A", currentPrice: 10)
        store.add(item)
        item.title = "B"
        store.update(item)
        XCTAssertEqual(store.items.first?.title, "B")
    }

    func test_active_excludes_purchased() {
        let store = ItemStore()
        store.add(WishlistItem(title: "A", currentPrice: 10, purchased: false))
        store.add(WishlistItem(title: "B", currentPrice: 20, purchased: true))
        XCTAssertEqual(store.active.count, 1)
        XCTAssertEqual(store.active.first?.title, "A")
    }

    func test_gifts_excludes_non_gifts() {
        let store = ItemStore()
        store.add(WishlistItem(title: "A", currentPrice: 10, isGift: true))
        store.add(WishlistItem(title: "B", currentPrice: 20, isGift: false))
        XCTAssertEqual(store.gifts.count, 1)
    }

    func test_totalMonthlyBurn_sums_recurring() {
        let store = ItemStore()
        store.add(WishlistItem(title: "A", currentPrice: 9.99, recurringPrice: 9.99, recurringCycle: .monthly))
        store.add(WishlistItem(title: "B", currentPrice: 100, recurringPrice: nil))
        XCTAssertEqual(store.totalMonthlyBurn, 9.99)
    }

    func test_mostUrgent_returns_below_threshold_first() {
        let store = ItemStore()
        let belowItem = WishlistItem(title: "Below", currentPrice: 50, alertThreshold: 100)
        let otherItem = WishlistItem(title: "Other", currentPrice: 80)
        store.add(otherItem)
        store.add(belowItem)
        XCTAssertEqual(store.mostUrgent?.title, "Below")
    }

    // MARK: - JSON round-trip

    func test_json_round_trip_preserves_items() throws {
        let store = ItemStore(items: [
            WishlistItem(title: "A", currentPrice: 10, memo: "First"),
            WishlistItem(title: "B", currentPrice: 20, isGift: true, giftRecipient: "Alice"),
        ])
        let data = try store.toJSON()
        let newStore = ItemStore()
        try newStore.fromJSON(data)
        XCTAssertEqual(newStore.items.count, 2)
        XCTAssertEqual(newStore.items[0].title, "A")
        XCTAssertEqual(newStore.items[1].giftRecipient, "Alice")
    }
}

// MARK: - DeepLinkTests

final class DeepLinkTests: XCTestCase {

    func test_parse_valid_item_url() {
        let id = UUID()
        let url = URL(string: "bundlewish://item/\(id.uuidString)")!
        if case .item(let parsed) = DeepLink.parse(url) {
            XCTAssertEqual(parsed, id)
        } else {
            XCTFail("Expected .item deep link")
        }
    }

    func test_parse_wrong_scheme_returns_nil() {
        let url = URL(string: "x-bundlewish://item/abc")!
        XCTAssertNil(DeepLink.parse(url))
    }

    func test_parse_invalid_uuid_returns_nil() {
        let url = URL(string: "bundlewish://item/not-a-uuid")!
        XCTAssertNil(DeepLink.parse(url))
    }
}

// MARK: - PriceCycleTests

final class PriceCycleTests: XCTestCase {

    func test_monthlyFactor_daily_is_30() {
        XCTAssertEqual(PriceCycle.daily.monthlyFactor, 30.0)
    }

    func test_monthlyFactor_monthly_is_1() {
        XCTAssertEqual(PriceCycle.monthly.monthlyFactor, 1.0)
    }

    func test_monthlyFactor_yearly_is_one_twelfth() {
        XCTAssertEqual(PriceCycle.yearly.monthlyFactor, 1.0 / 12.0, accuracy: 0.0001)
    }
}
