import Foundation
import SwiftData
import StreakKit
import WidgetKit

/// Every write goes through here so the app, Siri and the widget behave the same way.
struct HabitStore {
    let context: ModelContext
    var policy: StreakPolicy

    init(context: ModelContext, policy: StreakPolicy = .standard) {
        self.context = context
        self.policy = policy
    }

    func activeHabits() throws -> [Habit] {
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { !$0.isArchived },
            sortBy: [SortDescriptor(\.sortOrder), SortDescriptor(\.createdAt)]
        )
        return try context.fetch(descriptor)
    }

    func habit(id: UUID) throws -> Habit? {
        var descriptor = FetchDescriptor<Habit>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    func nextSortOrder() -> Int {
        let orders = (try? activeHabits())?.map(\.sortOrder) ?? []
        return (orders.max() ?? -1) + 1
    }

    /// Marks the habit done for the day containing `now`. Safe to call twice.
    @discardableResult
    func log(_ habit: Habit, now: Date = .now) -> StreakStats {
        setDone(habit, on: policy.key(for: now), done: true, loggedAt: now)
        return habit.stats(now: now, policy: policy)
    }

    /// Flips today's state. Reports the new stats and whether the result is a completion.
    func toggle(_ habit: Habit, now: Date = .now) -> (stats: StreakStats, didLog: Bool) {
        let today = policy.key(for: now)
        let willLog = !habit.isDone(on: today)
        setDone(habit, on: today, done: willLog, loggedAt: now)
        return (habit.stats(now: now, policy: policy), willLog)
    }

    func setDone(_ habit: Habit, on day: DayKey, done: Bool, loggedAt: Date = .now) {
        if done {
            guard habit.completion(on: day) == nil else { return }
            let completion = HabitCompletion(day: day, loggedAt: loggedAt)
            context.insert(completion)
            completion.habit = habit
        } else if let existing = habit.completion(on: day) {
            context.delete(existing)
        }
        save()
    }

    func delete(_ habit: Habit) {
        context.delete(habit)
        save()
    }

    func save() {
        do {
            try context.save()
        } catch {
            print("Ember: save failed: \(error)")
        }
        WidgetCenter.shared.reloadAllTimelines()
        WidgetCenter.shared.invalidateConfigurationRecommendations()
    }
}
