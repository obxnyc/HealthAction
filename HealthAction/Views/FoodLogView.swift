import SwiftUI

struct FoodLogView: View {
    @Environment(AppStore.self) private var store
    @State private var showAdd = false

    private var day: DayRecord { store.today }
    private var t: Targets { store.profile.targets }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Calories + macro progress against targets.
                    Card {
                        HStack(alignment: .lastTextBaseline) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(Int((t.calories - day.caloriesConsumed).rounded()))")
                                    .font(Theme.scoreboard(44))
                                    .foregroundStyle((t.calories - day.caloriesConsumed) >= 0 ? Theme.chalk : Theme.danger)
                                Text("CALORIES REMAINING")
                                    .font(.caption2.weight(.bold)).tracking(1)
                                    .foregroundStyle(Theme.chalkDim)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(Int(day.caloriesConsumed.rounded()))")
                                    .font(.title3.weight(.bold).monospacedDigit())
                                    .foregroundStyle(Theme.chalk)
                                Text("of \(Int(t.calories))")
                                    .font(.caption).foregroundStyle(Theme.chalkDim)
                            }
                        }
                        TargetBar(label: "Protein", value: day.proteinConsumed, target: t.protein, unit: "g", tint: Theme.gold)
                        TargetBar(label: "Carbs", value: day.carbsConsumed, target: t.carbs, unit: "g", tint: Theme.chalkDim)
                        TargetBar(label: "Fat", value: day.fatConsumed, target: t.fat, unit: "g", tint: Theme.chalkDim)
                    }

                    // Logged foods for today.
                    Card("Logged Today") {
                        if day.foods.isEmpty {
                            Text("Nothing logged yet. Tap “Add Food” to start.")
                                .font(.subheadline)
                                .foregroundStyle(Theme.chalkDim)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 8)
                        } else {
                            ForEach(day.foods) { food in
                                LoggedFoodRow(food: food)
                                if food.id != day.foods.last?.id {
                                    Divider().overlay(Theme.hairline)
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Theme.ironBlack.ignoresSafeArea())
            .navigationTitle("Food")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(Theme.gold)
                    }
                }
            }
            .sheet(isPresented: $showAdd) { AddFoodView() }
        }
    }
}

private struct LoggedFoodRow: View {
    @Environment(AppStore.self) private var store
    var food: LoggedFood
    @State private var showEdit = false

    var body: some View {
        Button { showEdit = true } label: {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(food.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.chalk)
                    Text("\(servingText) · P \(Int(food.totalProtein.rounded()))  C \(Int(food.totalCarbs.rounded()))  F \(Int(food.totalFat.rounded()))")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(Theme.chalkDim)
                }
                Spacer()
                Text("\(Int(food.totalCalories.rounded()))")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(Theme.gold)
                Text("cal").font(.caption2).foregroundStyle(Theme.chalkDim)
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showEdit) { EditServingsSheet(food: food) }
    }

    private var servingText: String {
        let s = food.servings
        let servingStr = s == s.rounded() ? String(Int(s)) : String(format: "%.1f", s)
        return "\(servingStr)×"
    }
}

/// Adjust the servings of an already-logged food, or remove it.
private struct EditServingsSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    var food: LoggedFood
    @State private var servings: Double = 1

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text(food.name)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Theme.chalk)
                    .multilineTextAlignment(.center)

                ServingsStepper(servings: $servings)

                Text("\(Int((food.calories * servings).rounded())) cal · P \(Int((food.protein * servings).rounded()))  C \(Int((food.carbs * servings).rounded()))  F \(Int((food.fat * servings).rounded()))")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(Theme.chalkDim)

                Button(role: .destructive) {
                    store.mutateToday { rec in rec.foods.removeAll { $0.id == food.id } }
                    dismiss()
                } label: {
                    Label("Remove from today", systemImage: "trash")
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                }
                .tint(Theme.danger)
                Spacer()
            }
            .padding(20)
            .background(Theme.ironBlack.ignoresSafeArea())
            .navigationTitle("Edit").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(Theme.chalkDim)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.mutateToday { rec in
                            if let idx = rec.foods.firstIndex(where: { $0.id == food.id }) {
                                rec.foods[idx].servings = servings
                            }
                        }
                        dismiss()
                    }.tint(Theme.gold)
                }
            }
            .onAppear { servings = food.servings }
        }
        .presentationDetents([.medium])
    }
}
