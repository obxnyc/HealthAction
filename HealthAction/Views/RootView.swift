import SwiftUI

struct RootView: View {
    @Environment(AppStore.self) private var store
    @Environment(HealthKitManager.self) private var health

    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Today", systemImage: "flame.fill") }
            FoodLogView()
                .tabItem { Label("Food", systemImage: "fork.knife") }
            TrendView()
                .tabItem { Label("Trend", systemImage: "chart.line.uptrend.xyaxis") }
            HistoryView()
                .tabItem { Label("History", systemImage: "calendar") }
        }
        .tint(Theme.gold)
        .task { await syncHealth() }
    }

    /// Ask for HealthKit access (once) and pull today's steps + latest weight.
    private func syncHealth() async {
        await health.requestAuthorization()
        async let steps = health.todaySteps()
        async let weight = health.latestWeight()
        let (s, w) = await (steps, weight)
        store.healthSyncEnabled = await health.didReceiveData
        store.applyHealth(weight: w, steps: s)
    }
}
