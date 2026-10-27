import SwiftUI
import SwiftData

@main
struct EmberApp: App {
    @State private var celebrations = CelebrationCenter()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(EmberModelContainer.shared)
        .environment(celebrations)
    }
}
