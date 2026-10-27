import AppIntents

struct EmberShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogHabitIntent(),
            phrases: ["Log a habit in \(.applicationName)"],
            shortTitle: "Log habit",
            systemImageName: "flame.fill"
        )
    }
}
