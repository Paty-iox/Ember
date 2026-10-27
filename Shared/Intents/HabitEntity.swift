import AppIntents
import SwiftData

struct HabitEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Habit"
    static var defaultQuery = HabitQuery()

    let id: UUID
    let name: String
    let symbolName: String

    init(habit: Habit) {
        id = habit.id
        name = habit.name
        symbolName = habit.symbolName
    }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", image: .init(systemName: symbolName))
    }
}

struct HabitQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [HabitEntity] {
        try await allHabits().filter { identifiers.contains($0.id) }
    }

    func suggestedEntities() async throws -> [HabitEntity] {
        try await allHabits()
    }

    @MainActor
    private func allHabits() throws -> [HabitEntity] {
        let store = HabitStore(context: EmberModelContainer.shared.mainContext)
        return try store.activeHabits().map { HabitEntity(habit: $0) }
    }
}
