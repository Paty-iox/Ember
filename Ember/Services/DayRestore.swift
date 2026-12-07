import Foundation
import SwiftData
import StreakKit

#if DEBUG
/// One-off repair for days when the app could not be opened, such as after the signing ran out.
///
/// Launch with `--log-days 20261204,20261205` to mark those days done for every habit.
/// Add `--log-habits "Zen,Read"` to limit it to the named habits. Safe to run twice.
enum DayRestore {
    /// The days named after `--log-days`, skipping anything that is not a real past or present day.
    static func days(in arguments: [String], today: DayKey, policy: StreakPolicy = .standard) -> [DayKey] {
        values(after: "--log-days", in: arguments)
            .compactMap { Int($0) }
            .compactMap { DayKey(intValue: $0) }
            .filter { policy.key(for: policy.date(for: $0)) == $0 && $0 <= today }
    }

    /// Lowercased habit names after `--log-habits`. Empty means every habit.
    static func habitNames(in arguments: [String]) -> Set<String> {
        Set(values(after: "--log-habits", in: arguments).map { $0.lowercased() })
    }

    /// Marks the requested days done and returns how many completions were added.
    @MainActor
    @discardableResult
    static func run(arguments: [String], context: ModelContext, now: Date = .now) -> Int {
        let store = HabitStore(context: context)
        let days = days(in: arguments, today: store.policy.key(for: now), policy: store.policy)
        guard !days.isEmpty else { return 0 }

        let names = habitNames(in: arguments)
        let habits = ((try? store.activeHabits()) ?? []).filter {
            names.isEmpty || names.contains($0.name.lowercased())
        }

        var added = 0
        for habit in habits {
            for day in days where !habit.isDone(on: day) {
                store.setDone(habit, on: day, done: true, loggedAt: now)
                added += 1
            }
        }
        print("Ember: restored \(added) logged days across \(habits.count) habits")
        return added
    }

    private static func values(after flag: String, in arguments: [String]) -> [String] {
        guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { return [] }
        return arguments[index + 1]
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
}
#endif
