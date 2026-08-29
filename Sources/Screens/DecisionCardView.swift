// DecisionCardView — the moral north star of BundleWish.
// Shows the single most-urgent item with a 1-word verdict (BUY/WAIT/SKIP).

import SwiftUI

struct DecisionCardView: View {
    @EnvironmentObject var store: ItemStore
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background(for: colorScheme).ignoresSafeArea()
                if let item = store.mostUrgent {
                    DecisionCard(item: item)
                        .padding(Theme.spaceL)
                } else {
                    EmptyDecisionView()
                }
            }
            .navigationTitle("Decision")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct DecisionCard: View {
    let item: WishlistItem
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: Theme.spaceL) {
            // The verdict — the moral north star
            Text(item.verdict().displayText)
                .font(Theme.verdictDisplay)
                .foregroundStyle(verdictColor)
                .kerning(-0.02)
                .accessibilityIdentifier("verdict_text")

            // Item title
            Text(item.title)
                .font(Theme.sectionTitle)
                .foregroundStyle(Theme.ink(for: colorScheme))
                .multilineTextAlignment(.center)

            // Price
            Text(item.currentPrice.asCurrency)
                .font(Theme.priceHero)
                .foregroundStyle(Theme.ink(for: colorScheme))
                .monospacedDigit()

            // Sparkline
            SparklineView(points: item.priceHistory.map { ($0.date, $0.price) })
                .frame(height: 80)
                .padding(.horizontal, Theme.spaceXL)

            // Why now
            VStack(spacing: Theme.spaceXS) {
                Text(verdictReason)
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.inkSoft(for: colorScheme))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()
        }
        .padding(Theme.spaceXL)
        .frame(maxWidth: .infinity)
        .background(Theme.background(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusCard, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.radiusCard, style: .continuous)
                .stroke(verdictColor.opacity(0.3), lineWidth: 1)
        )
    }

    private var verdictColor: Color {
        switch item.verdict() {
        case .buy:  return Theme.success
        case .wait: return Theme.accent
        case .skip: return Theme.danger
        }
    }

    private var verdictReason: String {
        if let t = item.alertThreshold, item.currentPrice <= t {
            return "Below your alert threshold of \(t.asCurrency)"
        }
        guard let score = item.dealScore() else {
            return "Add price history to get a verdict"
        }
        if score <= -1.0 {
            return "Price is below the 90-day average. Now is a good time."
        }
        if score >= 1.0 {
            return "Price is above the 90-day average. Consider waiting."
        }
        return "Price is in the typical range. No rush."
    }
}

struct EmptyDecisionView: View {
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        VStack(spacing: Theme.spaceM) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 64))
                .foregroundStyle(Theme.inkSoft(for: colorScheme))
            Text("Nothing to decide")
                .font(Theme.sectionTitle)
                .foregroundStyle(Theme.ink(for: colorScheme))
            Text("Add an item to your wishlist and set a price alert to see the Decision Card.")
                .font(Theme.bodyText)
                .foregroundStyle(Theme.inkSoft(for: colorScheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.spaceXL)
        }
    }
}

extension DecisionVerdict {
    var displayText: String {
        switch self {
        case .buy:  return "BUY"
        case .wait: return "WAIT"
        case .skip: return "SKIP"
        }
    }
}
