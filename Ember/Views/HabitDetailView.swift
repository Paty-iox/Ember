import SwiftUI
import SwiftData
import StreakKit

struct HabitDetailView: View {
    let habit: Habit

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(CelebrationCenter.self) private var celebrations

    @State private var grid = MonthGrid.month(containing: StreakPolicy.standard.key(for: .now))
    @State private var editing = false
    @State private var showingBackfill = false
    @State private var backfillDay: DayKey?
    @State private var burst = 0

    private let policy = StreakPolicy.standard

    var body: some View {
        if habit.isDeleted {
            EmptyView()
        } else {
            content
        }
    }

    private var content: some View {
        let today = policy.key(for: .now)
        let stats = habit.stats(policy: policy)
        let completed = habit.completedDays
        let last30 = StreakCalculator.completedCount(inLast: 30, completed: completed, today: today, policy: policy)
        let toNext = Milestones.next(after: stats.current) - stats.current
        let heldByFreeze = !stats.isDoneToday && stats.frozenDays.contains(policy.key(today, byAdding: -1))

        return ScrollView {
            VStack(spacing: 14) {
                Button(action: toggleToday) {
                    LogRing(isDone: stats.isDoneToday, symbolName: habit.symbolName, color: habit.color,
                            lineWidth: 9, symbolSize: 28, celebrate: burst)
                        .frame(width: 92, height: 92)
                        .overlay {
                            ParticleBurstView(trigger: burst, color: habit.color, particleCount: 40, duration: 1.1, delay: 0.46)
                                .frame(width: 190, height: 190)
                        }
                }
                .buttonStyle(.plain)

                Text(statusLine(stats))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                HStack(spacing: 6) {
                    StatTile(value: stats.current, label: "streak") {
                        StreakFlame(streak: stats.current, isFrozen: heldByFreeze, size: 13)
                    }
                    StatTile(value: stats.longest, label: "best") {
                        Image(systemName: "trophy.fill").foregroundStyle(.yellow)
                    }
                    StatTile(value: last30, label: "of 30") {
                        Image(systemName: "calendar").foregroundStyle(habit.color)
                    }
                }

                if stats.current > 0 {
                    Text(toNext == 1 ? "1 day to the next milestone" : "\(toNext) days to the next milestone")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                if let freezeLine = freezeLine(stats, today: today) {
                    Label(freezeLine, systemImage: "snowflake")
                        .font(.caption2)
                        .foregroundStyle(stats.freezesLeftThisWeek > 0 ? Color.cyan : Color.secondary)
                }

                VStack(spacing: 6) {
                    HStack {
                        Button {
                            grid = grid.shifted(byMonths: -1, policy: policy)
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                        .buttonStyle(.plain)

                        Spacer()
                        Text(policy.date(for: grid.firstDay), format: .dateTime.month(.wide).year())
                            .font(.headline)
                        Spacer()

                        Button {
                            grid = grid.shifted(byMonths: 1, policy: policy)
                        } label: {
                            Image(systemName: "chevron.right")
                        }
                        .buttonStyle(.plain)
                        .disabled(grid.firstDay > today)
                    }
                    .padding(.horizontal, 4)

                    MonthGridView(grid: grid, completed: completed, frozen: stats.frozenDays, today: today, color: habit.color) { day in
                        handleTap(on: day, today: today)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Last 12 weeks")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    HeatmapView(grid: HeatmapGrid.weeks(12, endingOn: today, policy: policy), completed: completed, frozen: stats.frozenDays, color: habit.color)
                }
            }
            .padding(.horizontal, 2)
        }
        .navigationTitle(habit.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    editing = true
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
            }
        }
        .sheet(isPresented: $editing) {
            HabitFormView(habit: habit) {
                dismiss()
            }
        }
        .confirmationDialog("Mark yesterday as done?", isPresented: $showingBackfill, titleVisibility: .visible) {
            Button("Mark done") {
                if let day = backfillDay {
                    HabitStore(context: context).setDone(habit, on: day, done: true)
                }
                backfillDay = nil
            }
            Button("Cancel", role: .cancel) {
                backfillDay = nil
            }
        }
    }

    private func statusLine(_ stats: StreakStats) -> String {
        if stats.isDoneToday { return "Done today" }
        if stats.isProtected { return "A freeze covers today if you miss it" }
        if stats.isAtRisk { return "Log today to keep the streak" }
        return "Tap to log today"
    }

    /// How many freezes this week still has, and the days that used one.
    private func freezeLine(_ stats: StreakStats, today: DayKey) -> String? {
        let weekStart = policy.weekStart(of: today)
        let used = stats.frozenDays.filter { $0 >= weekStart }.sorted()
        let left = stats.freezesLeftThisWeek

        guard let lastUsed = used.last else {
            guard left > 0 else { return nil }
            return left == 1 ? "Freeze ready this week" : "\(left) freezes ready this week"
        }
        if used.count == 1, left == 0 {
            return "Freeze used on \(policy.date(for: lastUsed).formatted(.dateTime.weekday(.wide)))"
        }
        let weekdays = used
            .map { policy.date(for: $0).formatted(.dateTime.weekday(.abbreviated)) }
            .formatted(.list(type: .and))
        if left == 0 { return "Freezes used \(weekdays)" }
        return left == 1 ? "1 freeze left, used \(weekdays)" : "\(left) freezes left, used \(weekdays)"
    }

    private func handleTap(on day: DayKey, today: DayKey) {
        if day == today {
            toggleToday()
        } else if day == policy.key(today, byAdding: -1) {
            if habit.isDone(on: day) {
                HabitStore(context: context).setDone(habit, on: day, done: false)
            } else {
                backfillDay = day
                showingBackfill = true
            }
        }
    }

    private func toggleToday() {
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

struct StatTile<Icon: View>: View {
    let value: Int
    let label: String
    @ViewBuilder var icon: () -> Icon

    var body: some View {
        VStack(spacing: 1) {
            icon()
                .font(.caption2)
                .frame(height: 16)
            Text("\(value)")
                .font(.system(.title3, design: .rounded, weight: .bold))
                .monospacedDigit()
            Text(label)
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(.fill.tertiary, in: RoundedRectangle(cornerRadius: 10))
    }
}
