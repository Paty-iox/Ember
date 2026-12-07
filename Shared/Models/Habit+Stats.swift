import Foundation
import StreakKit

extension Habit {
    /// Completions that have not been deleted in the current context.
    var liveCompletions: [HabitCompletion] {
        completions.filter { !$0.isDeleted }
    }

    var completedDays: Set<DayKey> {
        Set(liveCompletions.compactMap(\.day))
    }

    /// Every habit gets two automatic freezes per calendar week.
    static let freezePolicy = FreezePolicy.twoPerWeek

    func stats(now: Date = .now, policy: StreakPolicy = .standard) -> StreakStats {
        StreakCalculator.stats(completed: completedDays, now: now, policy: policy, freeze: Habit.freezePolicy)
    }

    func completion(on day: DayKey) -> HabitCompletion? {
        liveCompletions.first { $0.dayKey == day.intValue }
    }

    func isDone(on day: DayKey) -> Bool {
        completion(on: day) != nil
    }

    var hasReminder: Bool {
        reminderHour != nil && reminderMinute != nil
    }

    /// What the combined streak needs to know. The habit is expected from the day it was created.
    func history(policy: StreakPolicy = .standard) -> HabitHistory {
        HabitHistory(completed: completedDays, startDay: policy.key(for: createdAt))
    }
}

extension Collection where Element == Habit {
    /// Today's progress across these habits and the run of perfect days.
    /// A miss covered by a habit's freeze still counts, the same as it does for that habit's own streak.
    func dayStats(now: Date = .now, policy: StreakPolicy = .standard) -> DayStats {
        PerfectDayCalculator.stats(habits: map { $0.history(policy: policy) },
                                   now: now, policy: policy, freeze: Habit.freezePolicy)
    }
}
