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

    /// One habit per flame stage, each a day short of its next milestone. Launch with `--seed-showcase`.
    @MainActor
    static func seedShowcase(context: ModelContext) {
        let store = HabitStore(context: context)
        guard ((try? store.activeHabits()) ?? []).isEmpty else { return }

        let policy = StreakPolicy.standard
        let today = policy.key(for: .now)

        // (name, symbol, colour, days back from today that were logged)
        let plan: [(String, String, String, [Int])] = [
            ("New habit", "star.fill", "yellow", []),
            ("Three days", "leaf.fill", "green", Array(1...2)),
            ("One week", "figure.mind.and.body", "orange", Array(1...6)),
            ("One month", "book.fill", "blue", Array(1...29)),
            ("Hundred", "figure.run", "pink", Array(1...99)),
            ("On ice", "bed.double.fill", "purple", Array(2...6))
        ]
        for (order, entry) in plan.enumerated() {
            let habit = Habit(name: entry.0, symbolName: entry.1, colorName: entry.2, sortOrder: order)
            context.insert(habit)
            for offset in entry.3 {
                let completion = HabitCompletion(day: policy.key(today, byAdding: -offset))
                context.insert(completion)
                completion.habit = habit
            }
        }
        store.save()
    }
}
#endif
