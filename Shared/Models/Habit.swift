import Foundation
import SwiftData

@Model
final class Habit {
    var id: UUID = UUID()
    var name: String = ""
    var symbolName: String = "flame.fill"
    var colorName: String = "orange"
    var createdAt: Date = Date.now
    var sortOrder: Int = 0
    var isArchived: Bool = false
    var reminderHour: Int?
    var reminderMinute: Int?

    @Relationship(deleteRule: .cascade, inverse: \HabitCompletion.habit)
    var completions: [HabitCompletion] = []

    init(name: String,
         symbolName: String = "flame.fill",
         colorName: String = "orange",
         sortOrder: Int = 0,
         reminderHour: Int? = nil,
         reminderMinute: Int? = nil) {
        self.id = UUID()
        self.name = name
        self.symbolName = symbolName
        self.colorName = colorName
        self.createdAt = .now
        self.sortOrder = sortOrder
        self.isArchived = false
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
    }
}
