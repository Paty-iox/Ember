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
        // A freeze covered yesterday and today is still open, so the flame is on ice.
        let heldByFreeze = !done && stats.frozenDays.contains(StreakPolicy.standard.key(today, byAdding: -1))

        HStack(spacing: 10) {
            Button(action: toggle) {
                LogRing(isDone: done, symbolName: habit.symbolName, color: habit.color,
                        lineWidth: 4, symbolSize: 12, celebrate: burst)
                    .frame(width: 36, height: 36)
                    .overlay {
                        ParticleBurstView(trigger: burst, color: habit.color, delay: 0.46)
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
                        StreakFlame(streak: stats.current, isFrozen: heldByFreeze, size: 12)
                        Text("\(stats.current)")
                        if stats.isAtRisk {
                            Text("at risk")
                                .foregroundStyle(.secondary)
                        } else if stats.current > 0, stats.freezesLeftThisWeek > 0 {
                            HStack(spacing: 1) {
                                ForEach(0..<stats.freezesLeftThisWeek, id: \.self) { _ in
                                    Image(systemName: "snowflake")
                                }
                            }
                            .foregroundStyle(.cyan)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(stats.freezesLeftThisWeek == 1
                                                ? "1 freeze available"
                                                : "\(stats.freezesLeftThisWeek) freezes available")
                        }
                    }
                    .font(.caption2)
                    .foregroundStyle(heldByFreeze ? Color.cyan : (stats.current > 0 ? Color.orange : Color.secondary))
                }
            }
        }
    }

    private func toggle() {
        let result = HabitStore(context: context).toggle(habit)
        if result.didLog {
            burst += 1
            Haptics.ringClosed()
            celebrations.celebrateIfMilestone(habit: habit, stats: result.stats)
        } else {
            Haptics.ringOpened()
        }
        Task { await ReminderScheduler.reschedule(habits: [habit]) }
    }
}
