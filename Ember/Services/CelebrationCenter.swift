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

    /// Presents the celebration after a short pause, so the ring finishes closing first.
    func celebrateIfMilestone(habit: Habit, stats: StreakStats, after delay: Duration = .milliseconds(850)) {
        guard stats.isDoneToday, Milestones.isMilestone(stats.current) else { return }
        let celebration = Celebration(habitName: habit.name, colorName: habit.colorName, streak: stats.current)
        Task { @MainActor in
            try? await Task.sleep(for: delay)
            current = celebration
        }
    }

    func dismiss() {
        current = nil
    }
}
