import Foundation
import SwiftData

enum EmberModelContainer {
    /// One container per process. The app and the widget each open the same store file.
    static let shared: ModelContainer = {
        let schema = Schema([Habit.self, HabitCompletion.self])
        let configuration = ModelConfiguration("Ember", schema: schema, url: storeURL)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not open the Ember store: \(error)")
        }
    }()

    /// SQLite file inside the App Group so the widget sees the same data.
    /// Falls back to Application Support when the group container is unavailable.
    static let storeURL: URL = {
        let fileManager = FileManager.default
        let directory = fileManager.containerURL(forSecurityApplicationGroupIdentifier: AppGroup.identifier)
            ?? URL.applicationSupportDirectory
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appending(path: "Ember.store")
    }()
}
