import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(CelebrationCenter.self) private var celebrations
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TodayView()
            .overlay {
                if let celebration = celebrations.current {
                    CelebrationView(celebration: celebration) {
                        celebrations.dismiss()
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
                }
            }
            .animation(.easeInOut(duration: 0.25), value: celebrations.current)
            .task {
                #if DEBUG
                if CommandLine.arguments.contains("--seed-sample") {
                    SampleData.seedIfEmpty(context: context)
                } else if CommandLine.arguments.contains("--seed-showcase") {
                    SampleData.seedShowcase(context: context)
                }
                DayRestore.run(arguments: CommandLine.arguments, context: context)
                #endif
            }
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                let habits = (try? HabitStore(context: context).activeHabits()) ?? []
                Task { await ReminderScheduler.reschedule(habits: habits) }
            }
    }
}
