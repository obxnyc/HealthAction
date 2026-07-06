import Foundation

/// Stable `yyyy-MM-dd` keys used to identify a single day in the user's calendar.
/// Using a string key (rather than a raw `Date`) keeps day records comparable and
/// safe to use as dictionary keys across time-zone and DST boundaries.
enum DayKey {
    static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar.current
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func key(for date: Date) -> String { formatter.string(from: date) }
    static func date(from key: String) -> Date? { formatter.date(from: key) }
    static var today: String { key(for: Date()) }
}
