import SwiftUI

struct DashboardView: View {
    @Environment(AppStore.self) private var store
    @State private var showWeighIn = false
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    WeighInHero(showWeighIn: $showWeighIn)
                    ScoreboardRow()
                    StepsCard()
                    MacrosSummaryCard()
                    CheckInCard()
                }
                .padding(16)
            }
            .background(Theme.ironBlack.ignoresSafeArea())
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape.fill").foregroundStyle(Theme.chalkDim)
                    }
                }
            }
            .sheet(isPresented: $showWeighIn) { WeighInSheet() }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
    }
}

// MARK: - Hero

private struct WeighInHero: View {
    @Environment(AppStore.self) private var store
    @Binding var showWeighIn: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("WEIGH-IN")
                    .font(.caption.weight(.bold)).tracking(2)
                    .foregroundStyle(Theme.chalkDim)
                Spacer()
                Button {
                    showWeighIn = true
                } label: {
                    Label("Log", systemImage: "plus")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Theme.ironBlack)
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(Theme.goldGradient, in: Capsule())
                }
                .buttonStyle(.plain)
            }

            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text(Fmt.weight(store.currentWeight))
                    .font(Theme.scoreboard(64))
                    .foregroundStyle(Theme.chalk)
                Text("lbs")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Theme.chalkDim)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("GOAL")
                        .font(.caption2.weight(.bold)).tracking(1.5)
                        .foregroundStyle(Theme.chalkDim)
                    Text("\(Int(store.profile.goalWeight))")
                        .font(Theme.scoreboard(28))
                        .foregroundStyle(Theme.gold)
                }
            }

            // Progress bar from start → goal.
            VStack(spacing: 8) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.10))
                        Capsule()
                            .fill(Theme.goldGradient)
                            .frame(width: max(8, geo.size.width * store.progressToGoal))
                    }
                }
                .frame(height: 12)

                HStack {
                    Text("\(Fmt.signedLbs(store.lbsToGo)) lbs to go")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.chalk)
                    Spacer()
                    Text("\(Int((store.progressToGoal * 100).rounded()))% there")
                        .font(.subheadline.weight(.bold).monospacedDigit())
                        .foregroundStyle(Theme.gold)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Theme.gold.opacity(0.25), lineWidth: 1)
        )
    }
}

// MARK: - Scoreboard

private struct ScoreboardRow: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                StatTile(value: "\(store.checkInStreak)", label: "Day Streak", tint: Theme.gold)
                StatTile(value: "\(store.sessionsThisWeek)", label: "Sessions / wk")
            }
            HStack(spacing: 10) {
                StatTile(value: "\(store.cleanDaysThisWeek)", label: "Clean days / wk")
                StatTile(value: Fmt.signedLbs(store.lbsDown), label: "Lbs down", tint: Theme.good)
            }
        }
    }
}

// MARK: - Steps

private struct StepsCard: View {
    @Environment(AppStore.self) private var store

    private var steps: Int { store.today.steps ?? store.liveStepsToday ?? 0 }
    private var goal: Int { store.profile.targets.steps }
    private var fraction: Double { goal > 0 ? Double(steps) / Double(goal) : 0 }

    var body: some View {
        Card("Steps") {
            HStack(spacing: 18) {
                ZStack {
                    ProgressRing(fraction: fraction)
                    Image(systemName: "figure.walk")
                        .font(.title2)
                        .foregroundStyle(Theme.gold)
                }
                .frame(width: 74, height: 74)

                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .lastTextBaseline, spacing: 6) {
                        Text(steps.formatted())
                            .font(Theme.scoreboard(32))
                            .foregroundStyle(Theme.chalk)
                        Text("/ \(goal.formatted())")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(Theme.chalkDim)
                    }
                    Text(store.healthSyncEnabled ? "Synced from Apple Health" : "Not synced — enable Health or tap to edit")
                        .font(.caption)
                        .foregroundStyle(store.healthSyncEnabled ? Theme.good : Theme.chalkDim)
                    if steps >= goal && goal > 0 {
                        Text("Goal hit ✓").font(.caption.weight(.bold)).foregroundStyle(Theme.gold)
                    }
                }
                Spacer()
            }
        }
    }
}

// MARK: - Macros summary

private struct MacrosSummaryCard: View {
    @Environment(AppStore.self) private var store

    private var t: Targets { store.profile.targets }
    private var day: DayRecord { store.today }
    private var remaining: Int { Int((t.calories - day.caloriesConsumed).rounded()) }

    var body: some View {
        Card("Nutrition") {
            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text("\(remaining)")
                    .font(Theme.scoreboard(40))
                    .foregroundStyle(remaining >= 0 ? Theme.chalk : Theme.danger)
                Text("cal remaining")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.chalkDim)
                Spacer()
                Text("\(Int(day.caloriesConsumed.rounded())) / \(Int(t.calories)) cal")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(Theme.chalkDim)
            }
            TargetBar(label: "Protein", value: day.proteinConsumed, target: t.protein, unit: "g", tint: Theme.gold)
            TargetBar(label: "Carbs", value: day.carbsConsumed, target: t.carbs, unit: "g", tint: Theme.chalkDim)
            TargetBar(label: "Fat", value: day.fatConsumed, target: t.fat, unit: "g", tint: Theme.chalkDim)
        }
    }
}

// MARK: - Check-in

private struct CheckInCard: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        Card("Daily Check-In") {
            Text("WORKOUT")
                .font(.caption2.weight(.bold)).tracking(1.5)
                .foregroundStyle(Theme.chalkDim)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(WorkoutType.allCases) { type in
                    WorkoutChip(type: type, isSelected: store.today.workout == type) {
                        store.mutateToday { rec in
                            rec.workout = (rec.workout == type) ? nil : type
                        }
                    }
                }
            }

            Text("HABITS")
                .font(.caption2.weight(.bold)).tracking(1.5)
                .foregroundStyle(Theme.chalkDim)
                .padding(.top, 4)

            VStack(spacing: 8) {
                ForEach(Habit.allCases) { habit in
                    HabitToggle(habit: habit, isOn: store.today.habits.contains(habit)) {
                        store.mutateToday { rec in
                            if rec.habits.contains(habit) { rec.habits.remove(habit) }
                            else { rec.habits.insert(habit) }
                        }
                    }
                }
            }

            NoteField()
        }
    }
}

private struct WorkoutChip: View {
    var type: WorkoutType
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: type.symbol).font(.title3)
                Text(type.rawValue).font(.caption.weight(.semibold))
            }
            .foregroundStyle(isSelected ? Theme.ironBlack : Theme.chalk)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? AnyShapeStyle(Theme.goldGradient) : AnyShapeStyle(Theme.surfaceHigh),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isSelected ? Color.clear : Theme.hairline, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct NoteField: View {
    @Environment(AppStore.self) private var store
    @State private var text: String = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("NOTE")
                .font(.caption2.weight(.bold)).tracking(1.5)
                .foregroundStyle(Theme.chalkDim)
                .padding(.top, 4)
            TextField("How did today feel?", text: $text, axis: .vertical)
                .lineLimit(1...4)
                .focused($focused)
                .foregroundStyle(Theme.chalk)
                .padding(12)
                .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .onChange(of: focused) { _, isFocused in
                    if !isFocused { commit() }
                }
        }
        .onAppear { text = store.today.note }
        .onSubmit { commit() }
    }

    private func commit() {
        store.mutateToday { $0.note = text }
    }
}
