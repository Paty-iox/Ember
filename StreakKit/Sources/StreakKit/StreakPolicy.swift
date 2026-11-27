import Foundation

/// Decides which calendar day a moment in time belongs to.
public struct StreakPolicy: Sendable {
    public var calendar: Calendar

    /// Hour at which a new day starts. `0` is midnight. `3` means a habit logged
    /// at 2am still counts for the evening before, which suits late-night habits.
    public var dayStartHour: Int

    public init(calendar: Calendar = .autoupdatingCurrent, dayStartHour: Int = 0) {
        precondition((0...12).contains(dayStartHour), "dayStartHour must be between 0 and 12")
        self.calendar = calendar
        self.dayStartHour = dayStartHour
    }

    /// Midnight boundaries in the device's current calendar.
    public static let standard = StreakPolicy()

    /// The logical day that contains `date`.
    public func key(for date: Date) -> DayKey {
        let shifted = calendar.date(byAdding: .hour, value: -dayStartHour, to: date) ?? date
        return makeKey(from: shifted)
    }

    /// Midnight at the start of `key` in the policy's calendar. Use for display and grids.
    public func date(for key: DayKey) -> Date {
        let components = DateComponents(year: key.year, month: key.month, day: key.day)
        return calendar.date(from: components) ?? Date(timeIntervalSince1970: 0)
    }

    /// `key` moved forward (or back, when negative) by a number of days.
    public func key(_ key: DayKey, byAdding days: Int) -> DayKey {
        let base = date(for: key)
        let moved = calendar.date(byAdding: .day, value: days, to: base) ?? base
        return makeKey(from: moved)
    }

    /// Number of days from `from` to `to`. Positive when `to` is later.
    public func days(from: DayKey, to: DayKey) -> Int {
        calendar.dateComponents([.day], from: date(for: from), to: date(for: to)).day ?? 0
    }

    /// The moment the logical day containing `date` ends. Widgets refresh at this time.
    public func nextDayStart(after date: Date) -> Date {
        let tomorrow = key(key(for: date), byAdding: 1)
        let midnight = self.date(for: tomorrow)
        return calendar.date(byAdding: .hour, value: dayStartHour, to: midnight) ?? midnight
    }

    /// Weekday index of `key` relative to the calendar's first weekday: 0 is the first column of a week grid.
    public func weekdayOffset(of key: DayKey) -> Int {
        let weekday = calendar.component(.weekday, from: date(for: key))
        return (weekday - calendar.firstWeekday + 7) % 7
    }

    /// First day of the calendar week that contains `key`.
    public func weekStart(of key: DayKey) -> DayKey {
        self.key(key, byAdding: -weekdayOffset(of: key))
    }

    private func makeKey(from date: Date) -> DayKey {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return DayKey(year: components.year ?? 1970, month: components.month ?? 1, day: components.day ?? 1)
    }
}
