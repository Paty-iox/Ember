import AppIntents
import WidgetKit

/// Lets the user pick which habit a complication shows.
struct SelectHabitIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Choose Habit"
    static var description = IntentDescription("Pick the habit this complication shows.")

    @Parameter(title: "Habit")
    var habit: HabitEntity?
}
