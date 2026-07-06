import Foundation

/// The kind of session logged for a given day. `rest` still counts as a valid
/// check-in but does not add to the weekly training total.
enum WorkoutType: String, Codable, CaseIterable, Identifiable {
    case upper = "Upper"
    case lower = "Lower"
    case core = "Core"
    case cardio = "Cardio"
    case field = "Field"
    case rest = "Rest"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .upper: return "figure.strengthtraining.traditional"
        case .lower: return "figure.strengthtraining.functional"
        case .core: return "figure.core.training"
        case .cardio: return "figure.run"
        case .field: return "figure.american.football"
        case .rest: return "bed.double.fill"
        }
    }

    /// Whether this session counts toward the weekly "sessions trained" scoreboard.
    var isTraining: Bool { self != .rest }
}
