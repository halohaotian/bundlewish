// WishlistTab — the main tab. Shows the budget ribbon at top, then
// the list of active items with sparklines. Tap an item to see detail.

import SwiftUI

struct WishlistTab: View {
    @EnvironmentObject var store: ItemStore
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Theme.background(for: colorScheme).ignoresSafeArea()

                VStack(spacing: 0) {
                    BudgetRibbon()
                        .padding(.horizontal, Theme.spaceL)
                        .padding(.top, Theme.spaceS)

                    List {
                        ForEach(store.active) { item in
                            NavigationLink(value: item.id) {
                                ItemRow(item: item)
                            }
                            .listRowBackground(Theme.background(for: colorScheme))
                            .listRowSeparatorTint(Theme.divider(for: colorScheme))
                        }
                        .onDelete(perform: deleteItems)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Wishlist")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(for: UUID.self) { id in
                if let item = store.item(id: id) {
                    ItemDetailView(item: item)
                }
            }
        }
    }

    private func deleteItems(at offsets: IndexSet) {
        let toDelete = offsets.map { store.active[$0].id }
        toDelete.forEach { store.remove(id: $0) }
    }
}

/// Single row in the wishlist. Shows title, current price, and the sparkline.
struct ItemRow: View {
    let item: WishlistItem
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: Theme.spaceM) {
            VStack(alignment: .leading, spacing: Theme.spaceXS) {
                Text(item.title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Theme.ink(for: colorScheme))
                    .lineLimit(2)

                HStack(spacing: Theme.spaceS) {
                    Text(item.source.name)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(Theme.inkSoft(for: colorScheme))

                    if item.isGift {
                        Text("•")
                            .foregroundStyle(Theme.inkSoft(for: colorScheme))
                        Image(systemName: "gift.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.accent)
                        if let recipient = item.giftRecipient {
                            Text(recipient)
                                .font(.system(size: 13, weight: .regular))
                                .foregroundStyle(Theme.accent)
                        }
                    }
                }
            }

            Spacer()

            SparklineView(points: item.priceHistory.map { ($0.date, $0.price) })
                .frame(width: 60, height: 30)

            Text(item.currentPrice.asCurrency)
                .font(Theme.priceHero)
                .foregroundStyle(priceColor)
                .monospacedDigit()
        }
        .padding(.vertical, Theme.spaceS)
    }

    private var priceColor: Color {
        switch item.verdict() {
        case .buy:  return Theme.success
        case .wait: return Theme.ink(for: colorScheme)
        case .skip: return Theme.danger
        }
    }
}

// MARK: - Sample data for previews
extension WishlistItem {
    static var samples: [WishlistItem] {
        let now = Date()
        let cal = Calendar.current
        func pp(_ daysAgo: Int, _ price: Decimal) -> PricePoint {
            PricePoint(date: cal.date(byAdding: .day, value: -daysAgo, to: now)!, price: price)
        }
        return [
            WishlistItem(
                title: "Sonos One (Gen 2)",
                url: "https://example.com/sonos",
                currentPrice: 179.99,
                alertThreshold: 195.00,
                category: .electronics,
                source: .amazon,
                memo: "For the living room. Wait for Prime Day?",
                priceHistory: [
                    pp(89, 219.99), pp(60, 209.99), pp(30, 199.99),
                    pp(14, 189.99), pp(7, 184.99), pp(0, 179.99)
                ]
            ),
            WishlistItem(
                title: "Patagonia Better Sweater",
                url: nil,
                currentPrice: 139.00,
                category: .fashion,
                source: .etsy,
                memo: "Forest green, size M. REI sale might be cheaper.",
                priceHistory: [
                    pp(90, 149.00), pp(60, 145.00), pp(30, 145.00),
                    pp(14, 142.00), pp(0, 139.00)
                ]
            ),
            WishlistItem(
                title: "Snow Peak Hozuki Lantern",
                url: nil,
                currentPrice: 79.95,
                category: .home,
                source: .other,
                memo: "For camping. Already have the older one — not urgent.",
                isGift: false,
                priceHistory: [
                    pp(60, 89.95), pp(30, 84.95), pp(7, 79.95), pp(0, 79.95)
                ]
            ),
        ]
    }
}
