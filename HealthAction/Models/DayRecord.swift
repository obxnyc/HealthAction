import Foundation

/// Everything tracked for a single day: weigh-in, workout, habits, steps, note,
/// and the list of logged foods. One `DayRecord` per calendar day.
struct DayRecord: Identifiable, Codable {
    var id: String { dateKey }
    var dateKey: String
    var weight: Double?
    var workout: WorkoutType?
    var habits: Set<Habit> = []
    var steps: Int?
    var note: String = ""
    var foods: [LoggedFood] = []

    var caloriesConsumed: Double { foods.reduce(0) { $0 + $1.totalCalories } }
    var proteinConsumed: Double { foods.reduce(0) { $0 + $1.totalProtein } }
    var carbsConsumed: Double { foods.reduce(0) { $0 + $1.totalCarbs } }
    var fatConsumed: Double { foods.reduce(0) { $0 + $1.totalFat } }

    /// A day counts as "checked in" once any of the check-in fields are set.
    var didCheckIn: Bool {
        workout != nil || !habits.isEmpty || !note.isEmpty
    }

    var date: Date? { DayKey.date(from: dateKey) }
}

/// A single weigh-in point, used for the trend chart and current-weight lookups.
struct WeighIn: Identifiable, Hashable {
    var date: Date
    var weight: Double
    var id: Date { date }
}
