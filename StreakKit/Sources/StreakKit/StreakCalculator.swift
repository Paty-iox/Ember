import Foundation

/// How many missed days a habit may skip without losing its streak.
public struct FreezePolicy: Equatable, Sendable {
    /// Freezes granted per calendar week. Zero turns freezes off.
    public var perWeek: Int

    public init(perWeek: Int) {
        self.perWeek = max(0, perWeek)
    }

    public static let none = FreezePolicy(perWeek: 0)
    public static let onePerWeek = FreezePolicy(perWeek: 1)
    public static let twoPerWeek = FreezePolicy(perWeek: 2)
}

public struct StreakStats: Equatable, Sendable {
    /// Completed days in the live run. The run ends today, or yesterday while today is still open.
    /// Frozen days keep the run going but are not counted.
    public var current: Int
    public var longest: Int
    public var totalDays: Int
    public var isDoneToday: Bool
    public var lastCompleted: DayKey?
    /// Missed days that a freeze covered, so the streak carried on.
    public var frozenDays: Set<DayKey>
    /// Freezes still unused in the calendar week that contains today.
    public var freezesLeftThisWeek: Int

    /// Not logged today, but a freeze would cover the miss.
    public var isProtected: Bool { current > 0 && !isDoneToday && freezesLeftThisWeek > 0 }

    /// Not logged today and no freeze left. The streak breaks if today is missed.
    public var isAtRisk: Bool { current > 0 && !isDoneToday && freezesLeftThisWeek == 0 }

    public init(current: Int = 0,
                longest: Int = 0,
                totalDays: Int = 0,
                isDoneToday: Bool = false,
                lastCompleted: DayKey? = nil,
                frozenDays: Set<DayKey> = [],
                freezesLeftThisWeek: Int = 0) {
        self.current = current
        self.longest = longest
        self.totalDays = totalDays
        self.isDoneToday = isDoneToday
        self.lastCompleted = lastCompleted
        self.frozenDays = frozenDays
        self.freezesLeftThisWeek = freezesLeftThisWeek
    }
}

public enum StreakCalculator {
    public static func stats(completed: Set<DayKey>,
                             now: Date = .now,
                             policy: StreakPolicy = .standard,
                             freeze: FreezePolicy = .none) -> StreakStats {
        let today = policy.key(for: now)
        let result = evaluate(completed: completed, today: today, policy: policy, freeze: freeze)
        return StreakStats(
            current: result.current,
            longest: result.longest,
            totalDays: completed.count,
            isDoneToday: completed.contains(today),
            lastCompleted: completed.max(),
            frozenDays: result.frozenDays,
            freezesLeftThisWeek: result.freezesLeftThisWeek
        )
    }

    /// Duolingo rules: the run must include today, or yesterday if today has not been logged yet.
    /// With a freeze policy, a missed day inside a run is skipped instead of breaking it.
    public static func currentStreak(completed: Set<DayKey>,
                                     today: DayKey,
                                     policy: StreakPolicy = .standard,
                                     freeze: FreezePolicy = .none) -> Int {
        evaluate(completed: completed, today: today, policy: policy, freeze: freeze).current
    }

    public static func longestStreak(completed: Set<DayKey>,
                                     policy: StreakPolicy = .standard,
                                     freeze: FreezePolicy = .none) -> Int {
        guard let last = completed.max() else { return 0 }
        return evaluate(completed: completed, today: last, policy: policy, freeze: freeze).longest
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

    // MARK: - Evaluation

    struct Evaluation {
        var current = 0
        var longest = 0
        var frozenDays: Set<DayKey> = []
        var freezesLeftThisWeek = 0
    }

    /// Replays the history one day at a time, the way it happened.
    ///
    /// A missed day is frozen when a run is alive and that calendar week still has a freeze.
    /// Otherwise the run ends. Today is never a miss, because it is not over yet.
    /// Nothing is stored: logging a frozen day later hands the freeze back.
    static func evaluate(completed: Set<DayKey>, today: DayKey, policy: StreakPolicy, freeze: FreezePolicy) -> Evaluation {
        let past = completed.filter { $0 <= today }
        guard let first = past.min() else {
            return Evaluation(freezesLeftThisWeek: freeze.perWeek)
        }

        // Work in whole days since the first completion, so the replay itself needs no calendar maths.
        let firstDate = policy.date(for: first)
        func ordinal(_ key: DayKey) -> Int {
            policy.calendar.dateComponents([.day], from: firstDate, to: policy.date(for: key)).day ?? 0
        }
        let done = Set(past.map(ordinal))
        let todayOrdinal = ordinal(today)
        let firstWeekdayOffset = policy.weekdayOffset(of: first)
        func week(_ ordinal: Int) -> Int { (ordinal + firstWeekdayOffset) / 7 }

        var run = 0
        var longest = 0
        var frozen: [Int] = []
        var usedInWeek: [Int: Int] = [:]

        for day in 0...todayOrdinal {
            if done.contains(day) {
                run += 1
                longest = max(longest, run)
            } else if day == todayOrdinal {
                break
            } else if run > 0, usedInWeek[week(day), default: 0] < freeze.perWeek {
                usedInWeek[week(day), default: 0] += 1
                frozen.append(day)
            } else {
                run = 0
            }
        }

        return Evaluation(
            current: run,
            longest: longest,
            frozenDays: Set(frozen.map { policy.key(first, byAdding: $0) }),
            freezesLeftThisWeek: max(0, freeze.perWeek - usedInWeek[week(todayOrdinal), default: 0])
        )
    }
}
