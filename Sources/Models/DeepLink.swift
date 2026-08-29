// DeepLink — URL scheme handler for bundlewish://item/<uuid>
// Used for the WishlistView's navigation and Share Extension.

import Foundation

enum DeepLink {
    case item(UUID)

    static func parse(_ url: URL) -> DeepLink? {
        guard url.scheme == "bundlewish" else { return nil }
        let host = url.host ?? ""
        let path = url.pathComponents.dropFirst()  // remove leading "/"
        switch host {
        case "item":
            if let idStr = path.first, let id = UUID(uuidString: idStr) {
                return .item(id)
            }
            return nil
        default:
            return nil
        }
    }
}
