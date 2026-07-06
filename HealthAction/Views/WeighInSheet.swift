import SwiftUI

/// Log a weigh-in manually or pull the latest value from Apple Health. Manual
/// entries are also written back to Health so other apps stay in sync.
struct WeighInSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(HealthKitManager.self) private var health
    @Environment(\.dismiss) private var dismiss

    @State private var weightText: String = ""
    @State private var pulling = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 6) {
                        Text("TODAY'S WEIGHT")
                            .font(.caption.weight(.bold)).tracking(2)
                            .foregroundStyle(Theme.chalkDim)
                        HStack(alignment: .lastTextBaseline, spacing: 8) {
                            TextField("0.0", text: $weightText)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.center)
                                .font(Theme.scoreboard(56))
                                .foregroundStyle(Theme.chalk)
                                .frame(maxWidth: 220)
                            Text("lbs")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(Theme.chalkDim)
                        }
                    }
                    .padding(.top, 12)

                    if health.isAvailable {
                        Button {
                            Task { await pullFromHealth() }
                        } label: {
                            HStack {
                                if pulling { ProgressView().tint(Theme.chalk) }
                                else { Image(systemName: "heart.fill") }
                                Text("Pull latest from Apple Health")
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.chalk)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Theme.surfaceHigh, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }

                    Text("Goal \(Int(store.profile.goalWeight)) lbs · start \(Int(store.profile.startWeight)) lbs")
                        .font(.footnote)
                        .foregroundStyle(Theme.chalkDim)
                }
                .padding(16)
            }
            .background(Theme.ironBlack.ignoresSafeArea())
            .navigationTitle("Weigh-In")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(Theme.chalkDim)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .font(.headline)
                        .tint(Theme.gold)
                        .disabled(Double(weightText) == nil)
                }
            }
            .onAppear {
                if let w = store.today.weight { weightText = String(format: "%.1f", w) }
            }
        }
        .presentationDetents([.medium])
    }

    private func pullFromHealth() async {
        pulling = true
        await health.requestAuthorization()
        if let w = await health.latestWeight() {
            weightText = String(format: "%.1f", w)
        }
        pulling = false
    }

    private func save() {
        guard let value = Double(weightText) else { return }
        store.mutateToday { $0.weight = value }
        Task { await health.writeWeight(value) }
        dismiss()
    }
}
