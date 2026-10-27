import Foundation

public struct StreakStats: Equatable, Sendable {
    /// Consecutive days ending today, or ending yesterday while today is still open.
    public var current: Int
    public var longest: Int
    public var totalDays: Int
    public var isDoneToday: Bool
    public var lastCompleted: DayKey?

    /// The streak is alive only because of yesterday. It breaks if today is not logged.
    public var isAtRisk: Bool { current > 0 && !isDoneToday }

    public init(current: Int = 0, longest: Int = 0, totalDays: Int = 0, isDoneToday: Bool = false, lastCompleted: DayKey? = nil) {
        self.current = current
        self.longest = longest
        self.totalDays = totalDays
        self.isDoneToday = isDoneToday
        self.lastCompleted = lastCompleted
    }
}

public enum StreakCalculator {
    public static func stats(completed: Set<DayKey>, now: Date = .now, policy: StreakPolicy = .standard) -> StreakStats {
        let today = policy.key(for: now)
        return StreakStats(
            current: currentStreak(completed: completed, today: today, policy: policy),
            longest: longestStreak(completed: completed, policy: policy),
            totalDays: completed.count,
            isDoneToday: completed.contains(today),
            lastCompleted: completed.max()
        )
    }

    /// Duolingo rules: the run must include today, or yesterday if today has not been logged yet.
    public static func currentStreak(completed: Set<DayKey>, today: DayKey, policy: StreakPolicy = .standard) -> Int {
        let yesterday = policy.key(today, byAdding: -1)
        let anchor: DayKey
        if completed.contains(today) {
            anchor = today
        } else if completed.contains(yesterday) {
            anchor = yesterday
        } else {
            return 0
        }

        var count = 0
        var cursor = anchor
        while completed.contains(cursor) {
            count += 1
            cursor = policy.key(cursor, byAdding: -1)
        }
        return count
    }

    public static func longestStreak(completed: Set<DayKey>, policy: StreakPolicy = .standard) -> Int {
        var longest = 0
        var run = 0
        var previous: DayKey?
        for day in completed.sorted() {
            if let previous, policy.key(previous, byAdding: 1) == day {
                run += 1
            } else {
                run = 1
            }
            longest = max(longest, run)
            previous = day
        }
        return longest
    }

    /// How many of the last `days` days, counting today as one of them, were completed.
    public static func completedCount(inLast days: Int, completed: Set<DayKey>, today: DayKey, policy: StreakPolicy = .standard) -> Int {
        guard days > 0 else { return 0 }
        var count = 0
        var cursor = today
        for _ in 0..<days {
            if completed.contains(cursor) { count += 1 }
            cursor = policy.key(cursor, byAdding: -1)
        }
        return count
    }
}
