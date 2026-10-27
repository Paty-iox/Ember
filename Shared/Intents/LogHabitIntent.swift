import AppIntents
import SwiftData
import StreakKit

/// "Log Meditate" from Siri, Shortcuts, the Action button or the widget's button.
struct LogHabitIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Habit"
    static var description = IntentDescription("Marks a habit as done for today.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Habit")
    var habit: HabitEntity

    init() {}

    init(habit: HabitEntity) {
        self.habit = habit
    }

    static var parameterSummary: some ParameterSummary {
        Summary("Log \(\.$habit)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = HabitStore(context: EmberModelContainer.shared.mainContext)
        guard let model = try store.habit(id: habit.id) else {
            return .result(dialog: "That habit no longer exists.")
        }
        let stats = store.log(model)
        let dialog: IntentDialog = stats.current == 1
            ? "Logged \(model.name). Day one."
            : "Logged \(model.name). \(stats.current) days in a row."
        return .result(dialog: dialog)
    }
}
