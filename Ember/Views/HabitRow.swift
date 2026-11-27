import SwiftUI
import SwiftData
import StreakKit

/// One habit in the Today list: ring button on the left, details link on the right.
struct HabitRow: View {
    let habit: Habit
    let today: DayKey

    @Environment(\.modelContext) private var context
    @Environment(CelebrationCenter.self) private var celebrations
    @State private var burst = 0

    var body: some View {
        let stats = habit.stats(policy: .standard)
        let done = habit.isDone(on: today)

        HStack(spacing: 10) {
            Button(action: toggle) {
                ZStack {
                    RingView(progress: done ? 1 : 0, color: habit.color, lineWidth: 4)
                    Image(systemName: done ? "checkmark" : habit.symbolName)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(habit.color)
                        .contentTransition(.symbolEffect(.replace))
                }
                .frame(width: 36, height: 36)
                .overlay {
                    ParticleBurstView(trigger: burst, color: habit.color)
                        .frame(width: 84, height: 84)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(done ? "Mark \(habit.name) not done" : "Mark \(habit.name) done")

            NavigationLink {
                HabitDetailView(habit: habit)
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.headline)
                        .lineLimit(1)
                    HStack(spacing: 3) {
                        Image(systemName: "flame.fill")
                        Text("\(stats.current)")
                        if stats.isAtRisk {
                            Text("at risk")
                                .foregroundStyle(.secondary)
                        } else if stats.current > 0, stats.freezesLeftThisWeek > 0 {
                            Image(systemName: "snowflake")
                                .foregroundStyle(.cyan)
                                .accessibilityLabel("Freeze available")
                        }
                    }
                    .font(.caption2)
                    .foregroundStyle(stats.current > 0 ? Color.orange : Color.secondary)
                }
            }
        }
        .sensoryFeedback(.success, trigger: burst)
    }

    private func toggle() {
        let result = HabitStore(context: context).toggle(habit)
        if result.didLog {
            burst += 1
            celebrations.celebrateIfMilestone(habit: habit, stats: result.stats)
        }
        Task { await ReminderScheduler.reschedule(habits: [habit]) }
    }
}
