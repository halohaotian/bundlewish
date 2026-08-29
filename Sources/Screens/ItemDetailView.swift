// ItemDetailView — full detail page for a single item. Edit memo, threshold,
// mark purchased, view 90-day price history, see the verdict.

import SwiftUI

struct ItemDetailView: View {
    let item: WishlistItem
    @EnvironmentObject var store: ItemStore
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.spaceL) {
                // Title + price
                VStack(alignment: .leading, spacing: Theme.spaceS) {
                    Text(item.title)
                        .font(Theme.sectionTitle)
                        .foregroundStyle(Theme.ink(for: colorScheme))
                    HStack {
                        Text(item.currentPrice.asCurrency)
                            .font(Theme.priceHero)
                            .foregroundStyle(Theme.ink(for: colorScheme))
                            .monospacedDigit()
                        Spacer()
                        VerdictBadge(verdict: item.verdict())
                    }
                }

                // Sparkline
                SparklineView(points: item.priceHistory.map { ($0.date, $0.price) })
                    .frame(height: 100)
                    .padding(Theme.spaceM)
                    .background(Theme.background(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: Theme.radiusCard, style: .continuous))

                // Source
                HStack {
                    Text("Source")
                        .foregroundStyle(Theme.inkSoft(for: colorScheme))
                    Spacer()
                    Text(item.source.name)
                        .foregroundStyle(Theme.ink(for: colorScheme))
                }

                // Threshold
                if let t = item.alertThreshold {
                    HStack {
                        Text("Alert below")
                            .foregroundStyle(Theme.inkSoft(for: colorScheme))
                        Spacer()
                        Text(t.asCurrency)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink(for: colorScheme))
                    }
                }

                // Memo
                if !item.memo.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.spaceXS) {
                        Text("Memo")
                            .font(Theme.caption)
                            .foregroundStyle(Theme.inkSoft(for: colorScheme))
                        Text(item.memo)
                            .font(Theme.bodyText)
                            .foregroundStyle(Theme.ink(for: colorScheme))
                    }
                }

                // Gift
                if item.isGift, let r = item.giftRecipient {
                    HStack {
                        Image(systemName: "gift.fill")
                            .foregroundStyle(Theme.accent)
                        Text("For \(r)")
                            .foregroundStyle(Theme.ink(for: colorScheme))
                    }
                }

                // Mark purchased
                Button {
                    var copy = item
                    copy.purchased.toggle()
                    store.update(copy)
                    Haptics.success()
                    dismiss()
                } label: {
                    HStack {
                        Image(systemName: item.purchased ? "arrow.uturn.backward" : "checkmark")
                        Text(item.purchased ? "Undo purchase" : "Mark as purchased")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.spaceM)
                }
                .buttonStyle(.borderedProminent)
                .tint(item.purchased ? Theme.inkSoft(for: colorScheme) : Theme.success)
            }
            .padding(Theme.spaceL)
        }
        .background(Theme.background(for: colorScheme).ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct VerdictBadge: View {
    let verdict: DecisionVerdict
    var body: some View {
        Text(verdict.displayText)
            .font(.system(size: 13, weight: .heavy, design: .rounded))
            .padding(.horizontal, Theme.spaceM)
            .padding(.vertical, Theme.spaceXS)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
    private var color: Color {
        switch verdict {
        case .buy:  return Theme.success
        case .wait: return Theme.accent
        case .skip: return Theme.danger
        }
    }
}
