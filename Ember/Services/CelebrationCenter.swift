import Foundation
import Observation
import StreakKit

struct Celebration: Identifiable, Equatable {
    let id = UUID()
    let habitName: String
    let colorName: String
    let streak: Int
}

/// Holds the milestone overlay that the root view presents on top of everything.
@Observable
@MainActor
final class CelebrationCenter {
    var current: Celebration?

    func celebrateIfMilestone(habit: Habit, stats: StreakStats) {
        guard stats.isDoneToday, Milestones.isMilestone(stats.current) else { return }
        current = Celebration(habitName: habit.name, colorName: habit.colorName, streak: stats.current)
    }

    func dismiss() {
        current = nil
    }
}
