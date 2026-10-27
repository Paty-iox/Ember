import Foundation

/// A calendar day with no time zone attached. The unit of streak tracking.
///
/// Stored as `yyyymmdd` (see `intValue`) so a completion logged in Sydney still
/// counts as the same day after the watch changes time zone.
public struct DayKey: Hashable, Comparable, Codable, Sendable, CustomStringConvertible {
    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    /// `yyyymmdd`, e.g. 20261027. Handy for storage and predicates.
    public var intValue: Int { year * 10_000 + month * 100 + day }

    public init?(intValue: Int) {
        guard intValue > 0 else { return nil }
        let year = intValue / 10_000
        let month = (intValue / 100) % 100
        let day = intValue % 100
        guard (1...12).contains(month), (1...31).contains(day) else { return nil }
        self.init(year: year, month: month, day: day)
    }

    public static func < (lhs: DayKey, rhs: DayKey) -> Bool {
        lhs.intValue < rhs.intValue
    }

    public var description: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }
}
