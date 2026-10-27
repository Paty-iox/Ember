import Foundation

/// One month laid out as rows of seven, padded with `nil` so the first day sits under its weekday.
public struct MonthGrid: Equatable, Sendable {
    public let firstDay: DayKey
    public let dayCount: Int
    /// Very short weekday names starting from the calendar's first weekday, e.g. M T W T F S S.
    public let weekdaySymbols: [String]
    public let rows: [[DayKey?]]

    public var year: Int { firstDay.year }
    public var month: Int { firstDay.month }

    public static func month(containing key: DayKey, policy: StreakPolicy = .standard) -> MonthGrid {
        month(year: key.year, month: key.month, policy: policy)
    }

    public static func month(year: Int, month: Int, policy: StreakPolicy = .standard) -> MonthGrid {
        let calendar = policy.calendar
        let first = DayKey(year: year, month: month, day: 1)
        let firstDate = policy.date(for: first)
        let dayCount = calendar.range(of: .day, in: .month, for: firstDate)?.count ?? 30
        let leading = policy.weekdayOffset(of: first)

        var cells: [DayKey?] = Array(repeating: nil, count: leading)
        cells += (1...dayCount).map { DayKey(year: year, month: month, day: $0) }
        while cells.count % 7 != 0 { cells.append(nil) }

        let rows = stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<$0 + 7]) }

        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let shift = calendar.firstWeekday - 1
        let ordered = Array(symbols[shift...] + symbols[..<shift])

        return MonthGrid(firstDay: first, dayCount: dayCount, weekdaySymbols: ordered, rows: rows)
    }

    public func shifted(byMonths offset: Int, policy: StreakPolicy = .standard) -> MonthGrid {
        let base = policy.date(for: firstDay)
        let moved = policy.calendar.date(byAdding: .month, value: offset, to: base) ?? base
        let key = policy.key(for: moved)
        return MonthGrid.month(year: key.year, month: key.month, policy: policy)
    }
}

/// GitHub-style grid: one column per week, seven days per column, ending with the week that contains `today`.
public struct HeatmapGrid: Equatable, Sendable {
    public let weeks: [[DayKey]]
    public let today: DayKey

    public static func weeks(_ count: Int, endingOn today: DayKey, policy: StreakPolicy = .standard) -> HeatmapGrid {
        guard count > 0 else { return HeatmapGrid(weeks: [], today: today) }
        let thisWeekStart = policy.key(today, byAdding: -policy.weekdayOffset(of: today))
        let firstWeekStart = policy.key(thisWeekStart, byAdding: -7 * (count - 1))
        let weeks = (0..<count).map { week in
            (0..<7).map { day in policy.key(firstWeekStart, byAdding: week * 7 + day) }
        }
        return HeatmapGrid(weeks: weeks, today: today)
    }
}
