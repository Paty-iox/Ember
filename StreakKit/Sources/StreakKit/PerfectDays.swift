import Foundation

/// One habit's history, as the combined streak needs it.
public struct HabitHistory: Equatable, Sendable {
    public var completed: Set<DayKey>
    /// The first day the habit is expected. Earlier days ignore it.
    public var startDay: DayKey

    public init(completed: Set<DayKey>, startDay: DayKey) {
        self.completed = completed
        self.startDay = startDay
    }
}

/// Every habit taken together: how today is going and the run of perfect days.
public struct DayStats: Equatable, Sendable {
    /// Habits expected today.
    public var total: Int
    public var doneToday: Int
    /// Days in a row with nothing missed. The run ends today, or yesterday while today is still open.
    public var perfectStreak: Int

    public var isAllDoneToday: Bool { total > 0 && doneToday == total }

    public init(total: Int = 0, doneToday: Int = 0, perfectStreak: Int = 0) {
        self.total = total
        self.doneToday = doneToday
        self.perfectStreak = perfectStreak
    }
}

public enum PerfectDayCalculator {
    /// A day is perfect when every habit that had started was done, or had its miss covered by a freeze.
    /// A day on which every habit was frozen keeps the run going but is not counted.
    /// Pass `.none` as the freeze policy for the strict version, where only done counts.
    public static func stats(habits: [HabitHistory],
                             now: Date = .now,
                             policy: StreakPolicy = .standard,
                             freeze: FreezePolicy = .none) -> DayStats {
        let today = policy.key(for: now)
        guard !habits.isEmpty else { return DayStats() }

        // A habit logged before its start day counts from that first log.
        let tracked = habits.map { habit -> (start: DayKey, done: Set<DayKey>, frozen: Set<DayKey>) in
            let start = min(habit.startDay, habit.completed.min() ?? habit.startDay)
            let frozen = StreakCalculator.evaluate(completed: habit.completed, today: today,
                                                   policy: policy, freeze: freeze).frozenDays
            return (start, habit.completed, frozen)
        }

        let doneToday = tracked.filter { $0.done.contains(today) }.count
        var streak = doneToday == tracked.count ? 1 : 0

        guard let earliest = tracked.map(\.start).min() else {
            return DayStats(total: tracked.count, doneToday: doneToday, perfectStreak: streak)
        }

        var day = policy.key(today, byAdding: -1)
        while day >= earliest {
            let expected = tracked.filter { $0.start <= day }
            let kept = expected.allSatisfy { $0.done.contains(day) || $0.frozen.contains(day) }
            guard !expected.isEmpty, kept else { break }
            if expected.contains(where: { $0.done.contains(day) }) {
                streak += 1
            }
            day = policy.key(day, byAdding: -1)
        }

        return DayStats(total: tracked.count, doneToday: doneToday, perfectStreak: streak)
    }
}
