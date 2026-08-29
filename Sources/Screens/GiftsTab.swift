// GiftsTab — separate tab for items the user wants to buy for others.
// Shows recipient + occasion. Same row style as WishlistTab.

import SwiftUI

struct GiftsTab: View {
    @EnvironmentObject var store: ItemStore
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background(for: colorScheme).ignoresSafeArea()
                if store.gifts.isEmpty {
                    EmptyGiftsView()
                } else {
                    List {
                        ForEach(store.gifts) { item in
                            VStack(alignment: .leading, spacing: Theme.spaceXS) {
                                Text(item.title)
                                    .font(.system(size: 17, weight: .medium))
                                    .foregroundStyle(Theme.ink(for: colorScheme))
                                HStack {
                                    Image(systemName: "gift.fill")
                                        .font(.system(size: 13))
                                        .foregroundStyle(Theme.accent)
                                    if let recipient = item.giftRecipient {
                                        Text("For \(recipient)")
                                            .font(.system(size: 13))
                                            .foregroundStyle(Theme.accent)
                                    }
                                    Spacer()
                                    Text(item.currentPrice.asCurrency)
                                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                                        .foregroundStyle(Theme.ink(for: colorScheme))
                                        .monospacedDigit()
                                }
                            }
                            .padding(.vertical, Theme.spaceS)
                            .listRowBackground(Theme.background(for: colorScheme))
                            .listRowSeparatorTint(Theme.divider(for: colorScheme))
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Gifts")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct EmptyGiftsView: View {
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        VStack(spacing: Theme.spaceM) {
            Image(systemName: "gift.fill")
                .font(.system(size: 64))
                .foregroundStyle(Theme.inkSoft(for: colorScheme))
            Text("No gifts tracked")
                .font(Theme.sectionTitle)
                .foregroundStyle(Theme.ink(for: colorScheme))
            Text("Add a gift to your wishlist by toggling the 'Gift' option.")
                .font(Theme.bodyText)
                .foregroundStyle(Theme.inkSoft(for: colorScheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.spaceXL)
        }
    }
}
