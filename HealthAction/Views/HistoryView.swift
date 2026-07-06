import SwiftUI

struct HistoryView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    if store.sortedDays.isEmpty {
                        ContentUnavailableView("No history yet", systemImage: "calendar",
                                               description: Text("Your logged days will appear here."))
                            .padding(.top, 60)
                    } else {
                        ForEach(store.sortedDays) { day in
                            NavigationLink { DayEditorView(dateKey: day.dateKey) } label: {
                                HistoryRow(day: day)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
            }
            .background(Theme.ironBlack.ignoresSafeArea())
            .navigationTitle("History")
        }
    }
}

private struct HistoryRow: View {
    @Environment(AppStore.self) private var store
    var day: DayRecord

    private var target: Targets { store.profile.targets }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(dateLabel).font(.subheadline.weight(.bold)).foregroundStyle(Theme.chalk)
                Spacer()
                if let w = day.weight {
                    Text("\(Fmt.weight(w)) lbs")
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundStyle(Theme.gold)
                }
            }

            HStack(spacing: 16) {
                if let workout = day.workout {
                    metric(icon: workout.symbol, text: workout.rawValue)
                }
                metric(icon: "flame.fill", text: "\(Int(day.caloriesConsumed.rounded())) cal")
                metric(icon: "figure.walk", text: Fmt.int(day.steps))
                metric(icon: "checkmark.seal.fill", text: "\(day.habits.count)/4")
            }

            if !day.note.isEmpty {
                Text(day.note).font(.caption).foregroundStyle(Theme.chalkDim).lineLimit(2)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    private func metric(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.caption2).foregroundStyle(Theme.chalkDim)
            Text(text).font(.caption.monospacedDigit()).foregroundStyle(Theme.chalk)
        }
    }

    private var dateLabel: String {
        guard let date = day.date else { return day.dateKey }
        return date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }
}
