// RootView — main tab container for BundleWish.
// Five tabs: Wishlist / Decision / Gifts / Settings / (placeholder for Add).
// All tabs use TabView with SF Symbols only (no emoji per anti-AI rule).

import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: ItemStore
    @State private var showAddSheet = false
    @State private var selectedTab: Int = {
        // UITest launch-argument hook: -bundlewish-route <host>
        if let route = ProcessInfo.processInfo.arguments.first(where: { $0 == "-bundlewish-route" }),
           let index = ProcessInfo.processInfo.arguments.firstIndex(of: route),
           index + 1 < ProcessInfo.processInfo.arguments.count {
            let host = ProcessInfo.processInfo.arguments[index + 1]
            switch host {
            case "wishlist": return 0
            case "decision": return 1
            case "gifts": return 2
            case "settings": return 3
            default: return 0
            }
        }
        return 0
    }()

    var body: some View {
        TabView(selection: $selectedTab) {
            WishlistTab()
                .tabItem {
                    Label("Wishlist", systemImage: "tag.fill")
                }
                .tag(0)

            DecisionCardView()
                .tabItem {
                    Label("Decision", systemImage: "checkmark.seal.fill")
                }
                .tag(1)

            GiftsTab()
                .tabItem {
                    Label("Gifts", systemImage: "gift.fill")
                }
                .tag(2)

            SettingsTab()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .tint(Theme.accent)
        .sheet(isPresented: $showAddSheet) {
            AddItemSheet()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
}

#Preview {
    RootView()
        .environmentObject(ItemStore(items: WishlistItem.samples))
        .preferredColorScheme(.light)
}
