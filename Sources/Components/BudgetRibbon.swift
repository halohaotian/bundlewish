// BudgetRibbon — the 4pt hairline progress bar at the top.
// Shows "spent / budget" for the current month. Calm awareness, not guilt-trip.

import SwiftUI

struct BudgetRibbon: View {
    @EnvironmentObject var store: ItemStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var monthlyBudget: Decimal = 500.00
    @State private var showDetail = false

    private var spent: Decimal {
        store.items
            .filter { $0.purchased }
            .reduce(Decimal(0)) { $0 + $1.currentPrice }
    }

    private var progress: Double {
        let budget = NSDecimalNumber(decimal: monthlyBudget).doubleValue
        let s = NSDecimalNumber(decimal: spent).doubleValue
        guard budget > 0 else { return 0 }
        return min(s / budget, 1.0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spaceXS) {
            HStack {
                Text("This month")
                    .font(Theme.caption)
                    .foregroundStyle(Theme.inkSoft(for: colorScheme))
                Spacer()
                Text("\(spent.asCurrency) of \(monthlyBudget.asCurrency)")
                    .font(Theme.caption)
                    .foregroundStyle(Theme.ink(for: colorScheme))
                    .monospacedDigit()
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Theme.divider(for: colorScheme))
                        .frame(height: 4)
                    Capsule()
                        .fill(progress >= 1.0 ? Theme.danger : Theme.accent)
                        .frame(width: geo.size.width * progress, height: 4)
                        .animation(Theme.ribbonRollover, value: progress)
                }
            }
            .frame(height: 4)
            .contentShape(Rectangle())
            .onTapGesture {
                Haptics.light()
                showDetail = true
            }
        }
        .sheet(isPresented: $showDetail) {
            BudgetDetailSheet(monthlyBudget: $monthlyBudget, spent: spent)
                .presentationDetents([.medium])
        }
    }
}

struct BudgetDetailSheet: View {
    @EnvironmentObject var store: ItemStore
    @Binding var monthlyBudget: Decimal
    let spent: Decimal
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            Form {
                Section("Monthly budget") {
                    HStack {
                        Text("$")
                        TextField("500", value: $monthlyBudget, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                Section("Spent this month") {
                    HStack {
                        Text("Total")
                        Spacer()
                        Text(spent.asCurrency).monospacedDigit()
                    }
                    ForEach(store.items.filter { $0.purchased }) { item in
                        HStack {
                            Text(item.title).lineLimit(1)
                            Spacer()
                            Text(item.currentPrice.asCurrency)
                                .foregroundStyle(Theme.inkSoft(for: colorScheme))
                                .monospacedDigit()
                        }
                    }
                }
            }
            .navigationTitle("Budget")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
