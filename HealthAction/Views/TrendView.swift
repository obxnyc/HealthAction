import SwiftUI
import Charts

struct TrendView: View {
    @Environment(AppStore.self) private var store

    private var points: [WeighIn] { store.weighIns }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Card("Weight Trend") {
                        if points.count < 2 {
                            Text("Log at least two weigh-ins to see your trend.")
                                .font(.subheadline).foregroundStyle(Theme.chalkDim)
                                .frame(maxWidth: .infinity, minHeight: 180)
                        } else {
                            chart.frame(height: 260)
                        }
                    }

                    HStack(spacing: 10) {
                        StatTile(value: Fmt.weight(store.currentWeight), label: "Current", tint: Theme.chalk)
                        StatTile(value: "\(Int(store.profile.goalWeight))", label: "Goal", tint: Theme.gold)
                        StatTile(value: Fmt.signedLbs(store.lbsDown), label: "Lbs down", tint: Theme.good)
                    }

                    if let rate = weeklyRate {
                        Card("Pace") {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(Fmt.signedLbs(abs(rate))) lbs / week")
                                        .font(.title3.weight(.bold)).foregroundStyle(Theme.chalk)
                                    Text("Recent average · target \(Fmt.signedLbs(store.profile.paceLbsPerWeek))")
                                        .font(.caption).foregroundStyle(Theme.chalkDim)
                                }
                                Spacer()
                                Image(systemName: rate <= 0 ? "arrow.down.right" : "arrow.up.right")
                                    .font(.title2)
                                    .foregroundStyle(rate <= 0 ? Theme.good : Theme.danger)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Theme.ironBlack.ignoresSafeArea())
            .navigationTitle("Trend")
        }
    }

    private var chart: some View {
        Chart {
            RuleMark(y: .value("Goal", store.profile.goalWeight))
                .foregroundStyle(Theme.gold.opacity(0.9))
                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                .annotation(position: .top, alignment: .leading) {
                    Text("Goal \(Int(store.profile.goalWeight))")
                        .font(.caption2.weight(.bold)).foregroundStyle(Theme.gold)
                }

            ForEach(points) { point in
                LineMark(x: .value("Date", point.date), y: .value("Weight", point.weight))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(Theme.goldGradient)
                    .lineStyle(StrokeStyle(lineWidth: 3))

                AreaMark(x: .value("Date", point.date), y: .value("Weight", point.weight))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(LinearGradient(colors: [Theme.gold.opacity(0.25), .clear],
                                                    startPoint: .top, endPoint: .bottom))

                PointMark(x: .value("Date", point.date), y: .value("Weight", point.weight))
                    .foregroundStyle(Theme.chalk)
                    .symbolSize(30)
            }
        }
        .chartYScale(domain: yDomain)
        .chartYAxis { AxisMarks { AxisGridLine().foregroundStyle(Theme.hairline); AxisValueLabel().foregroundStyle(Theme.chalkDim) } }
        .chartXAxis { AxisMarks { AxisGridLine().foregroundStyle(Theme.hairline); AxisValueLabel().foregroundStyle(Theme.chalkDim) } }
    }

    private var yDomain: ClosedRange<Double> {
        let weights = points.map(\.weight) + [store.profile.goalWeight]
        let lo = (weights.min() ?? store.profile.goalWeight) - 3
        let hi = (weights.max() ?? store.profile.startWeight) + 3
        return lo...hi
    }

    /// Average lbs/week between the first and last weigh-in.
    private var weeklyRate: Double? {
        guard let first = points.first, let last = points.last, first.date != last.date else { return nil }
        let weeks = last.date.timeIntervalSince(first.date) / (7 * 24 * 3600)
        guard weeks > 0 else { return nil }
        return (last.weight - first.weight) / weeks
    }
}
