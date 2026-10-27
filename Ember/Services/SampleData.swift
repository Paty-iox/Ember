import Foundation
import SwiftData
import StreakKit

#if DEBUG
/// Demo data for the simulator. Launch with `--seed-sample` to load it into an empty store.
enum SampleData {
    @MainActor
    static func seedIfEmpty(context: ModelContext) {
        let store = HabitStore(context: context)
        guard ((try? store.activeHabits()) ?? []).isEmpty else { return }

        let policy = StreakPolicy.standard
        let today = policy.key(for: .now)

        let meditate = Habit(name: "Meditate", symbolName: "figure.mind.and.body", colorName: "orange", sortOrder: 0)
        let read = Habit(name: "Read", symbolName: "book.fill", colorName: "blue", sortOrder: 1)
        let run = Habit(name: "Run", symbolName: "figure.run", colorName: "green", sortOrder: 2)
        for habit in [meditate, read, run] {
            context.insert(habit)
        }

        // Six days ending yesterday: logging today reaches the one-week milestone.
        for offset in 1...6 {
            store.setDone(meditate, on: policy.key(today, byAdding: -offset), done: true)
        }
        // Twelve days including today, with patchy history before that.
        for offset in 0...11 {
            store.setDone(read, on: policy.key(today, byAdding: -offset), done: true)
        }
        for offset in [14, 15, 17, 20, 21, 22, 23, 28, 30, 31, 35, 40, 41, 42, 50, 55] {
            store.setDone(read, on: policy.key(today, byAdding: -offset), done: true)
        }
        // Two days ending yesterday.
        for offset in 1...2 {
            store.setDone(run, on: policy.key(today, byAdding: -offset), done: true)
        }
    }
}
#endif
