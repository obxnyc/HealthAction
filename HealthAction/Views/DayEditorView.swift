import SwiftUI

/// Edit any past (or present) day: weight, workout, habits, steps, note.
/// Food entries are shown read-only here; edit them from the Food tab for today.
struct DayEditorView: View {
    @Environment(AppStore.self) private var store
    var dateKey: String

    private var day: DayRecord { store.record(for: dateKey) }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Card("Weight") {
                    HStack {
                        Text("Weigh-in").foregroundStyle(Theme.chalk)
                        Spacer()
                        DecimalField(value: Binding(
                            get: { day.weight },
                            set: { newValue in store.mutate(dateKey) { $0.weight = newValue } }),
                            placeholder: "—", suffix: "lbs")
                    }
                }

                Card("Steps") {
                    HStack {
                        Text("Steps").foregroundStyle(Theme.chalk)
                        Spacer()
                        IntField(value: Binding(
                            get: { day.steps },
                            set: { newValue in store.mutate(dateKey) { $0.steps = newValue } }),
                            placeholder: "—")
                    }
                }

                Card("Workout") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                        ForEach(WorkoutType.allCases) { type in
                            Button {
                                store.mutate(dateKey) { rec in
                                    rec.workout = (rec.workout == type) ? nil : type
                                }
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: type.symbol).font(.title3)
                                    Text(type.rawValue).font(.caption.weight(.semibold))
                                }
                                .foregroundStyle(day.workout == type ? Theme.ironBlack : Theme.chalk)
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(day.workout == type ? AnyShapeStyle(Theme.goldGradient) : AnyShapeStyle(Theme.surfaceHigh),
                                            in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Card("Habits") {
                    ForEach(Habit.allCases) { habit in
                        HabitToggle(habit: habit, isOn: day.habits.contains(habit)) {
                            store.mutate(dateKey) { rec in
                                if rec.habits.contains(habit) { rec.habits.remove(habit) }
                                else { rec.habits.insert(habit) }
                            }
                        }
                    }
                }

                if !day.foods.isEmpty {
                    Card("Food (\(Int(day.caloriesConsumed.rounded())) cal)") {
                        ForEach(day.foods) { food in
                            HStack {
                                Text(food.name).font(.subheadline).foregroundStyle(Theme.chalk)
                                Spacer()
                                Text("\(Int(food.totalCalories.rounded())) cal")
                                    .font(.caption.monospacedDigit()).foregroundStyle(Theme.chalkDim)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }

                Card("Note") {
                    NoteEditor(dateKey: dateKey)
                }
            }
            .padding(16)
        }
        .background(Theme.ironBlack.ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var title: String {
        guard let date = day.date else { return dateKey }
        return date.formatted(.dateTime.month(.abbreviated).day().year())
    }
}

private struct NoteEditor: View {
    @Environment(AppStore.self) private var store
    var dateKey: String
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        TextField("Add a note", text: $text, axis: .vertical)
            .lineLimit(1...5)
            .focused($focused)
            .foregroundStyle(Theme.chalk)
            .padding(12)
            .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .onAppear { text = store.record(for: dateKey).note }
            .onChange(of: focused) { _, isFocused in
                if !isFocused { store.mutate(dateKey) { $0.note = text } }
            }
    }
}

/// A right-aligned decimal entry that commits an optional Double.
struct DecimalField: View {
    @Binding var value: Double?
    var placeholder: String
    var suffix: String?
    @State private var text = ""

    var body: some View {
        HStack(spacing: 6) {
            TextField(placeholder, text: $text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 90)
                .foregroundStyle(Theme.chalk)
                .onChange(of: text) { _, newValue in
                    value = Double(newValue)
                }
            if let suffix { Text(suffix).foregroundStyle(Theme.chalkDim) }
        }
        .onAppear { text = value.map { String(format: "%.1f", $0) } ?? "" }
    }
}

/// A right-aligned integer entry that commits an optional Int.
struct IntField: View {
    @Binding var value: Int?
    var placeholder: String
    @State private var text = ""

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(.numberPad)
            .multilineTextAlignment(.trailing)
            .frame(maxWidth: 110)
            .foregroundStyle(Theme.chalk)
            .onChange(of: text) { _, newValue in
                value = Int(newValue)
            }
            .onAppear { text = value.map(String.init) ?? "" }
    }
}
