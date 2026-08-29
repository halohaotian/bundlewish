// SettingsTab — user preferences, budget, and data export.
// No account, no cloud, no tracking. Just data control.

import SwiftUI

struct SettingsTab: View {
    @EnvironmentObject var store: ItemStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var monthlyBudget: Double = 500.0

    var body: some View {
        NavigationStack {
            Form {
                Section("Budget") {
                    HStack {
                        Text("Monthly limit")
                        Spacer()
                        TextField("500", value: $monthlyBudget, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: 100)
                    }
                }

                Section("Data") {
                    Button {
                        exportJSON()
                    } label: {
                        Label("Export wishlist as JSON", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        // placeholder for import
                    } label: {
                        Label("Import from JSON", systemImage: "square.and.arrow.down")
                    }
                    .foregroundStyle(Theme.inkSoft(for: colorScheme))
                }

                Section("Notifications") {
                    HStack {
                        Label("Price drop alerts", systemImage: "bell.badge.fill")
                        Spacer()
                        Image(systemName: "checkmark")
                            .foregroundStyle(Theme.success)
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0 (1)").foregroundStyle(Theme.inkSoft(for: colorScheme))
                    }
                    HStack {
                        Text("Made with care in")
                        Spacer()
                        Text("🌅 Cupertino").foregroundStyle(Theme.inkSoft(for: colorScheme))
                    }
                }

                Section {
                    Text("BundleWish is offline-first. Your wishlist lives on your device. We don't have a server. We don't track you. We don't sell your data.")
                        .font(Theme.caption)
                        .foregroundStyle(Theme.inkSoft(for: colorScheme))
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func exportJSON() {
        guard let data = try? store.toJSON() else { return }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("bundlewish-\(Int(Date.now.timeIntervalSince1970)).json")
        try? data.write(to: url, options: .atomic)
        Haptics.success()
        // Share sheet would go here in real build; we just log for now
        print("[BundleWish] Exported JSON to: \(url.path)")
    }
}
