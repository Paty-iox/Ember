import Foundation
import SwiftData
import StreakKit

@Model
final class HabitCompletion {
    /// The logical day as `yyyymmdd`. See `DayKey`.
    var dayKey: Int = 0
    var loggedAt: Date = Date.now
    var habit: Habit?

    init(day: DayKey, loggedAt: Date = .now) {
        self.dayKey = day.intValue
        self.loggedAt = loggedAt
    }

    var day: DayKey? { DayKey(intValue: dayKey) }
}
