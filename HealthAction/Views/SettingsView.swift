import SwiftUI

/// Profile + targets editor. Everything the estimator seeds stays hand-editable.
struct SettingsView: View {
    @Environment(AppStore.self) private var store
    @Environment(HealthKitManager.self) private var health
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            // Bind directly into the store's profile so edits persist on change.
            @Bindable var store = store

            Form {
                statsSection(store: store)
                goalSection(store: store)
                estimatorSection
                targetsSection(store: store)
                healthSection
            }
            .scrollContentBackground(.hidden)
            .background(Theme.ironBlack.ignoresSafeArea())
            .tint(Theme.gold)
            .navigationTitle("Profile & Targets")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { store.save(); dismiss() }.tint(Theme.gold)
                }
            }
        }
    }

    // MARK: Stats

    private func statsSection(store: AppStore) -> some View {
        Section("You") {
            HeightRow(inches: Binding(
                get: { store.profile.heightInches },
                set: { store.profile.heightInches = $0 }))

            Stepper(value: Binding(get: { store.profile.age }, set: { store.profile.age = $0 }), in: 13...100) {
                LabeledContent("Age", value: "\(store.profile.age)")
            }

            Picker("Sex", selection: Binding(get: { store.profile.sex }, set: { store.profile.sex = $0 })) {
                ForEach(Sex.allCases) { Text($0.rawValue).tag($0) }
            }

            Picker("Activity", selection: Binding(get: { store.profile.activity }, set: { store.profile.activity = $0 })) {
                ForEach(ActivityLevel.allCases) { level in
                    Text(level.rawValue).tag(level)
                }
            }
        }
    }

    // MARK: Goal

    private func goalSection(store: AppStore) -> some View {
        Section("Cut") {
            LabeledDecimal(title: "Start weight", value: Binding(
                get: { store.profile.startWeight }, set: { store.profile.startWeight = $0 }), suffix: "lbs")
            LabeledDecimal(title: "Goal weight", value: Binding(
                get: { store.profile.goalWeight }, set: { store.profile.goalWeight = $0 }), suffix: "lbs")
            LabeledDecimal(title: "Pace", value: Binding(
                get: { store.profile.paceLbsPerWeek }, set: { store.profile.paceLbsPerWeek = $0 }), suffix: "lbs/wk")
            LabeledContent("Est. timeline", value: "\(store.profile.estimatedWeeks) weeks")
                .foregroundStyle(Theme.chalkDim)
        }
    }

    // MARK: Estimator

    private var estimate: MacroEstimate {
        let weight = store.currentWeight ?? store.profile.startWeight
        return Estimator.estimate(sex: store.profile.sex,
                                  weightLbs: weight,
                                  heightInches: store.profile.heightInches,
                                  age: store.profile.age,
                                  activity: store.profile.activity,
                                  paceLbsPerWeek: store.profile.paceLbsPerWeek)
    }

    private var estimatorSection: some View {
        Section {
            LabeledContent("Maintenance", value: "\(Int(estimate.maintenanceCalories)) cal")
            LabeledContent("Suggested calories", value: "\(Int(estimate.calories)) cal")
            LabeledContent("Protein / Carbs / Fat",
                           value: "\(Int(estimate.protein)) / \(Int(estimate.carbs)) / \(Int(estimate.fat)) g")
            Button {
                store.recomputeTargets()
            } label: {
                Label("Apply estimate to targets", systemImage: "wand.and.stars")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.gold)
            .foregroundStyle(Theme.ironBlack)
        } header: {
            Text("Mifflin-St Jeor Estimate")
        } footer: {
            Text("Based on your latest weigh-in (or start weight). Applying overwrites the targets below; you can still fine-tune each one by hand.")
        }
    }

    // MARK: Targets

    private func targetsSection(store: AppStore) -> some View {
        Section("Daily Targets") {
            LabeledDecimal(title: "Calories", value: Binding(
                get: { store.profile.targets.calories }, set: { store.profile.targets.calories = $0 }), suffix: "cal")
            LabeledDecimal(title: "Protein", value: Binding(
                get: { store.profile.targets.protein }, set: { store.profile.targets.protein = $0 }), suffix: "g")
            LabeledDecimal(title: "Carbs", value: Binding(
                get: { store.profile.targets.carbs }, set: { store.profile.targets.carbs = $0 }), suffix: "g")
            LabeledDecimal(title: "Fat", value: Binding(
                get: { store.profile.targets.fat }, set: { store.profile.targets.fat = $0 }), suffix: "g")
            LabeledInt(title: "Steps", value: Binding(
                get: { store.profile.targets.steps }, set: { store.profile.targets.steps = $0 }))
            Stepper(value: Binding(get: { store.profile.targets.trainingPerWeek },
                                   set: { store.profile.targets.trainingPerWeek = $0 }), in: 0...14) {
                LabeledContent("Training / week", value: "\(store.profile.targets.trainingPerWeek)")
            }
        }
    }

    // MARK: Health

    private var healthSection: some View {
        Section {
            HStack {
                Image(systemName: "heart.fill").foregroundStyle(store.healthSyncEnabled ? Theme.good : Theme.chalkDim)
                Text(store.healthSyncEnabled ? "Apple Health connected" : "Apple Health not connected")
                    .foregroundStyle(Theme.chalk)
            }
            Button("Re-check Health access") {
                Task {
                    await health.requestAuthorization()
                    async let s = health.todaySteps()
                    async let w = health.latestWeight()
                    let (steps, weight) = await (s, w)
                    store.healthSyncEnabled = health.didReceiveData
                    store.applyHealth(weight: weight, steps: steps)
                }
            }
            .tint(Theme.gold)
        } header: {
            Text("Apple Health")
        } footer: {
            Text("Steps and weight sync automatically when access is granted. If it stays off, enable HealthAction under Settings ▸ Health ▸ Data Access. Manual entry always works.")
        }
    }
}

// MARK: - Small form controls

private struct HeightRow: View {
    @Binding var inches: Double

    private var feet: Int { Int(inches) / 12 }
    private var remInches: Double { inches - Double(feet * 12) }

    var body: some View {
        HStack {
            Text("Height")
            Spacer()
            Picker("Feet", selection: Binding(
                get: { feet },
                set: { inches = Double($0 * 12) + remInches })) {
                ForEach(4...7, id: \.self) { Text("\($0) ft").tag($0) }
            }
            .pickerStyle(.menu).tint(Theme.gold)
            Picker("Inches", selection: Binding(
                get: { Int(remInches.rounded()) },
                set: { inches = Double(feet * 12 + $0) })) {
                ForEach(0...11, id: \.self) { Text("\($0) in").tag($0) }
            }
            .pickerStyle(.menu).tint(Theme.gold)
        }
    }
}

private struct LabeledDecimal: View {
    var title: String
    @Binding var value: Double
    var suffix: String

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: $value, format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 90)
            Text(suffix).foregroundStyle(Theme.chalkDim)
        }
    }
}

private struct LabeledInt: View {
    var title: String
    @Binding var value: Int

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: $value, format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 90)
        }
    }
}
