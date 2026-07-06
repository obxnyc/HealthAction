import Foundation

/// The four daily eating-habit checkboxes tracked on the check-in.
enum Habit: String, Codable, CaseIterable, Identifiable {
    case proteinTarget
    case ateClean
    case noLateNight
    case hydrated

    var id: String { rawValue }

    var title: String {
        switch self {
        case .proteinTarget: return "Hit protein target"
        case .ateClean: return "Ate clean"
        case .noLateNight: return "No late-night eating"
        case .hydrated: return "Hydrated"
        }
    }

    var symbol: String {
        switch self {
        case .proteinTarget: return "bolt.fill"
        case .ateClean: return "leaf.fill"
        case .noLateNight: return "moon.zzz.fill"
        case .hydrated: return "drop.fill"
        }
    }
}
