// AddItemSheet — modal sheet for adding a new wishlist item.
// Uses presentationDetents([.medium, .large]) for the iOS-native sheet feel.

import SwiftUI

struct AddItemSheet: View {
    @EnvironmentObject var store: ItemStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var title: String = ""
    @State private var priceString: String = ""
    @State private var thresholdString: String = ""
    @State private var sourceIndex: Int = 3
    @State private var memo: String = ""
    @State private var isGift: Bool = false
    @State private var giftRecipient: String = ""
    @State private var isRecurring: Bool = false

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        Decimal(string: priceString) != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Item") {
                    TextField("Title", text: $title)
                    TextField("Price (e.g. 99.99)", text: $priceString)
                        .keyboardType(.decimalPad)
                }
                Section("Source") {
                    Picker("Store", selection: $sourceIndex) {
                        ForEach(Array(ItemSource.presets.enumerated()), id: \.offset) { idx, src in
                            Text(src.name).tag(idx)
                        }
                    }
                }
                Section("Alert") {
                    Toggle("Alert me when below price", isOn: .constant(false))
                    TextField("Threshold (e.g. 79.99)", text: $thresholdString)
                        .keyboardType(.decimalPad)
                }
                Section("Gift") {
                    Toggle("This is a gift", isOn: $isGift)
                    if isGift {
                        TextField("Recipient name", text: $giftRecipient)
                    }
                }
                Section("Recurring") {
                    Toggle("This is a subscription / recurring", isOn: $isRecurring)
                }
                Section("Memo") {
                    TextField("Why I want this (one line)", text: $memo, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Add to Wishlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
        }
    }

    private func save() {
        guard let price = Decimal(string: priceString) else { return }
        let threshold = Decimal(string: thresholdString)
        let src = ItemSource.presets[sourceIndex]
        let item = WishlistItem(
            title: title.trimmingCharacters(in: .whitespaces),
            currentPrice: price,
            alertThreshold: threshold,
            category: .other,
            source: src,
            memo: memo,
            isGift: isGift,
            giftRecipient: isGift ? giftRecipient : nil
        )
        store.add(item)
        Haptics.success()
        dismiss()
    }
}
