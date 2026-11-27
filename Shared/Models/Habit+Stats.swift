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

    /// Every habit gets one automatic freeze per calendar week.
    static let freezePolicy = FreezePolicy.onePerWeek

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
}
