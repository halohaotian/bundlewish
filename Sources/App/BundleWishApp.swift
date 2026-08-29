// BundleWishApp — app entry point. Creates the in-memory store, sets
// the color scheme, and shows the root tab view.

import SwiftUI

@main
struct BundleWishApp: App {
    @StateObject private var store = ItemStore(items: WishlistItem.samples)

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(nil)  // follow system
        }
    }
}
