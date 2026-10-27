import Foundation
@testable import StreakKit

enum Fixture {
    /// Gregorian, Sydney time, weeks start on Monday. Fixed so tests do not depend on the machine.
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Australia/Sydney")!
        calendar.locale = Locale(identifier: "en_AU")
        calendar.firstWeekday = 2
        return calendar
    }

    static let policy = StreakPolicy(calendar: calendar, dayStartHour: 0)
    static let lateNightPolicy = StreakPolicy(calendar: calendar, dayStartHour: 3)

    static func day(_ year: Int, _ month: Int, _ day: Int) -> DayKey {
        DayKey(year: year, month: month, day: day)
    }

    static func moment(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    /// `count` consecutive days ending on `last`.
    static func run(endingOn last: DayKey, count: Int, policy: StreakPolicy = policy) -> Set<DayKey> {
        Set((0..<count).map { policy.key(last, byAdding: -$0) })
    }
}
