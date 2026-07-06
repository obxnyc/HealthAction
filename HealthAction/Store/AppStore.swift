import Foundation
import Observation

/// The single source of truth for the app. Holds the profile, all day records,
/// and the saved-food library, persists them to a JSON file in the Documents
/// directory, and exposes the derived scoreboard values.
@Observable
final class AppStore {
    var profile: Profile
    var days: [String: DayRecord]
    var savedFoods: [SavedFood]

    /// Surfaced Health status for the UI (manual entry always stays available).
    var healthSyncEnabled: Bool = false
    var liveStepsToday: Int?

    private let saveURL: URL

    init(saveURL: URL? = nil) {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.saveURL = saveURL ?? dir.appendingPathComponent("healthaction.json")

        if let data = try? Data(contentsOf: self.saveURL),
           let state = try? JSONDecoder().decode(PersistedState.self, from: data) {
            profile = state.profile
            days = state.days
            savedFoods = state.savedFoods
        } else {
            profile = .default
            days = [:]
            savedFoods = SavedFood.starterLibrary
        }
    }

    // MARK: - Persistence

    private struct PersistedState: Codable {
        var profile: Profile
        var days: [String: DayRecord]
        var savedFoods: [SavedFood]
    }

    func save() {
        let state = PersistedState(profile: profile, days: days, savedFoods: savedFoods)
        guard let data = try? JSONEncoder().encode(state) else { return }
        try? data.write(to: saveURL, options: [.atomic])
    }

    // MARK: - Day access

    func record(for key: String) -> DayRecord {
        days[key] ?? DayRecord(dateKey: key)
    }

    var today: DayRecord { record(for: DayKey.today) }

    func update(_ record: DayRecord) {
        days[record.dateKey] = record
        save()
    }

    func mutateToday(_ block: (inout DayRecord) -> Void) {
        mutate(DayKey.today, block)
    }

    func mutate(_ key: String, _ block: (inout DayRecord) -> Void) {
        var rec = record(for: key)
        block(&rec)
        update(rec)
    }

    // MARK: - Weigh-ins

    /// All weigh-ins, sorted oldest → newest.
    var weighIns: [WeighIn] {
        days.values
            .compactMap { rec -> WeighIn? in
                guard let w = rec.weight, let d = rec.date else { return nil }
                return WeighIn(date: d, weight: w)
            }
            .sorted { $0.date < $1.date }
    }

    var currentWeight: Double? { weighIns.last?.weight }

    // MARK: - Scoreboard

    var lbsDown: Double {
        guard let current = currentWeight else { return 0 }
        return max(0, profile.startWeight - current)
    }

    /// 0...1 progress from start weight to goal weight.
    var progressToGoal: Double {
        let total = profile.startWeight - profile.goalWeight
        guard total > 0, let current = currentWeight else { return 0 }
        return min(1, max(0, (profile.startWeight - current) / total))
    }

    var lbsToGo: Double {
        guard let current = currentWeight else { return max(0, profile.startWeight - profile.goalWeight) }
        return max(0, current - profile.goalWeight)
    }

    /// Consecutive days with a check-in, ending today (or yesterday if today
    /// isn't logged yet, so an unfinished today doesn't zero the streak).
    var checkInStreak: Int {
        let cal = Calendar.current
        var day = Date()
        if !record(for: DayKey.key(for: day)).didCheckIn {
            day = cal.date(byAdding: .day, value: -1, to: day) ?? day
        }
        var streak = 0
        while record(for: DayKey.key(for: day)).didCheckIn {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return streak
    }

    private func currentWeekKeys() -> [String] {
        let cal = Calendar.current
        guard let interval = cal.dateInterval(of: .weekOfYear, for: Date()) else { return [] }
        var keys: [String] = []
        var day = interval.start
        while day < interval.end {
            keys.append(DayKey.key(for: day))
            guard let next = cal.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return keys
    }

    var sessionsThisWeek: Int {
        currentWeekKeys().filter { record(for: $0).workout?.isTraining == true }.count
    }

    var cleanDaysThisWeek: Int {
        currentWeekKeys().filter { record(for: $0).habits.contains(.ateClean) }.count
    }

    /// Day records sorted newest → oldest, for the history list.
    var sortedDays: [DayRecord] {
        days.values.sorted { $0.dateKey > $1.dateKey }
    }

    // MARK: - Saved foods

    func addSavedFood(_ food: SavedFood) {
        if let idx = savedFoods.firstIndex(where: { $0.id == food.id }) {
            savedFoods[idx] = food
        } else {
            savedFoods.insert(food, at: 0)
        }
        save()
    }

    func deleteSavedFood(_ food: SavedFood) {
        savedFoods.removeAll { $0.id == food.id }
        save()
    }

    // MARK: - Estimator

    /// Recompute targets from the current profile stats and write them in.
    func recomputeTargets(basedOn weight: Double? = nil) {
        let w = weight ?? currentWeight ?? profile.startWeight
        let est = Estimator.estimate(sex: profile.sex,
                                     weightLbs: w,
                                     heightInches: profile.heightInches,
                                     age: profile.age,
                                     activity: profile.activity,
                                     paceLbsPerWeek: profile.paceLbsPerWeek)
        profile.targets.calories = est.calories
        profile.targets.protein = est.protein
        profile.targets.carbs = est.carbs
        profile.targets.fat = est.fat
        save()
    }

    // MARK: - Health sync

    /// Fold values pulled from HealthKit into today's record. Weight is only
    /// filled if the user hasn't already logged a weigh-in today.
    func applyHealth(weight: Double?, steps: Int?) {
        if let steps { liveStepsToday = steps }
        mutateToday { rec in
            if let steps { rec.steps = steps }
            if let weight, rec.weight == nil { rec.weight = weight }
        }
    }
}
