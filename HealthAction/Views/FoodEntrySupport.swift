import SwiftUI

/// A mutable working copy of a food while it's being configured before logging.
struct FoodDraft {
    var name: String = ""
    var servingLabel: String = "1 serving"
    var calories: Double = 0
    var protein: Double = 0
    var carbs: Double = 0
    var fat: Double = 0
    var servings: Double = 1

    init() {}

    init(from food: SavedFood) {
        name = food.name
        servingLabel = food.servingLabel
        calories = food.calories
        protein = food.protein
        carbs = food.carbs
        fat = food.fat
    }

    init(from hit: FoodHit) {
        name = hit.displayName
        servingLabel = hit.servingLabel
        calories = hit.calories
        protein = hit.protein
        carbs = hit.carbs
        fat = hit.fat
    }

    var savedFood: SavedFood {
        SavedFood(name: name, servingLabel: servingLabel, calories: calories, protein: protein, carbs: carbs, fat: fat)
    }

    var loggedFood: LoggedFood {
        LoggedFood(name: name, servings: servings, calories: calories, protein: protein, carbs: carbs, fat: fat)
    }
}

/// Set servings (and optionally save to the library) before adding a food to today.
struct ConfigureAndLogSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State var draft: FoodDraft
    /// Whether this food is already in the saved library (from the Library tab).
    var alreadySaved: Bool
    @State private var saveToLibrary = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                VStack(spacing: 4) {
                    Text(draft.name)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Theme.chalk)
                        .multilineTextAlignment(.center)
                    Text(draft.servingLabel)
                        .font(.subheadline)
                        .foregroundStyle(Theme.chalkDim)
                }

                ServingsStepper(servings: $draft.servings)

                // Live totals for the chosen servings.
                HStack(spacing: 10) {
                    MacroPill(value: Int((draft.calories * draft.servings).rounded()), label: "cal", tint: Theme.gold)
                    MacroPill(value: Int((draft.protein * draft.servings).rounded()), label: "P")
                    MacroPill(value: Int((draft.carbs * draft.servings).rounded()), label: "C")
                    MacroPill(value: Int((draft.fat * draft.servings).rounded()), label: "F")
                }

                if !alreadySaved {
                    Toggle("Save to my library", isOn: $saveToLibrary)
                        .tint(Theme.gold)
                        .foregroundStyle(Theme.chalk)
                }

                Spacer()
            }
            .padding(20)
            .background(Theme.ironBlack.ignoresSafeArea())
            .navigationTitle("Add Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(Theme.chalkDim)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        if saveToLibrary { store.addSavedFood(draft.savedFood) }
                        store.mutateToday { $0.foods.append(draft.loggedFood) }
                        dismiss()
                    }.font(.headline).tint(Theme.gold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

private struct MacroPill: View {
    var value: Int
    var label: String
    var tint: Color = Theme.chalk
    var body: some View {
        VStack(spacing: 2) {
            Text("\(value)").font(.headline.monospacedDigit()).foregroundStyle(tint)
            Text(label).font(.caption2).foregroundStyle(Theme.chalkDim)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// A −/＋ stepper for servings with 0.5 increments and a direct-entry field.
struct ServingsStepper: View {
    @Binding var servings: Double

    var body: some View {
        HStack(spacing: 20) {
            stepButton("minus") { servings = max(0.5, servings - 0.5) }
            VStack(spacing: 0) {
                Text(servings, format: .number.precision(.fractionLength(0...1)))
                    .font(Theme.scoreboard(40))
                    .foregroundStyle(Theme.chalk)
                Text("servings").font(.caption).foregroundStyle(Theme.chalkDim)
            }
            .frame(minWidth: 120)
            stepButton("plus") { servings = min(50, servings + 0.5) }
        }
    }

    private func stepButton(_ symbol: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.chalk)
                .frame(width: 54, height: 54)
                .background(Theme.surfaceHigh, in: Circle())
        }
        .buttonStyle(.plain)
    }
}
