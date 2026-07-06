import Foundation

enum Sex: String, Codable, CaseIterable, Identifiable {
    case male = "Male"
    case female = "Female"
    var id: String { rawValue }
}

enum ActivityLevel: String, Codable, CaseIterable, Identifiable {
    case sedentary = "Sedentary"
    case light = "Lightly active"
    case moderate = "Moderately active"
    case veryActive = "Very active"
    case extraActive = "Extra active"

    var id: String { rawValue }

    var multiplier: Double {
        switch self {
        case .sedentary: return 1.2
        case .light: return 1.375
        case .moderate: return 1.55
        case .veryActive: return 1.725
        case .extraActive: return 1.9
        }
    }

    var detail: String {
        switch self {
        case .sedentary: return "Little or no exercise"
        case .light: return "1–3 sessions / week"
        case .moderate: return "3–5 sessions / week"
        case .veryActive: return "6–7 sessions / week"
        case .extraActive: return "Hard training / physical job"
        }
    }
}

/// The editable daily targets. Seeded by the estimator but the user can override
/// any single value by hand.
struct Targets: Codable {
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var steps: Int
    var trainingPerWeek: Int
}

/// The single profile record: stats, start/goal weight, cut pace, and targets.
struct Profile: Codable {
    var heightInches: Double
    var age: Int
    var sex: Sex
    var activity: ActivityLevel
    var startWeight: Double
    var goalWeight: Double
    /// Cut pace in lbs lost per week.
    var paceLbsPerWeek: Double
    var targets: Targets

    /// Estimated calendar weeks to reach goal at the current pace.
    var estimatedWeeks: Int {
        let toLose = max(0, startWeight - goalWeight)
        guard paceLbsPerWeek > 0 else { return 0 }
        return Int((toLose / paceLbsPerWeek).rounded())
    }

    static let `default` = Profile(
        heightInches: 72.5,
        age: 32,
        sex: .male,
        activity: .moderate,
        startWeight: 215,
        goalWeight: 196,
        paceLbsPerWeek: 1.5,
        targets: Targets(calories: 2300, protein: 215, carbs: 190, fat: 75, steps: 10000, trainingPerWeek: 5)
    )
}
