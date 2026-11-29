import WidgetKit
import SwiftUI
import AppIntents
import SwiftData
import StreakKit

struct HabitSnapshot {
    var entity: HabitEntity?
    var name: String
    var symbolName: String
    var colorName: String
    var streak: Int
    var doneToday: Bool

    /// Shown in the widget gallery, which does not pass a habit. Kept generic so it is not mistaken for real data.
    static let placeholder = HabitSnapshot(entity: nil, name: "Your habit", symbolName: "flame.fill",
                                           colorName: "orange", streak: 7, doneToday: false)
}

struct HabitEntry: TimelineEntry {
    let date: Date
    /// `nil` when the user has no habits yet.
    let snapshot: HabitSnapshot?
}

struct HabitProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> HabitEntry {
        HabitEntry(date: .now, snapshot: .placeholder)
    }

    func snapshot(for configuration: SelectHabitIntent, in context: Context) async -> HabitEntry {
        // Gallery previews show the habit each entry is for. The sample only appears when there are no habits yet.
        let entry = await entry(for: configuration)
        return entry.snapshot == nil ? placeholder(in: context) : entry
    }

    func timeline(for configuration: SelectHabitIntent, in context: Context) async -> Timeline<HabitEntry> {
        let entry = await entry(for: configuration)
        let nextDay = StreakPolicy.standard.nextDayStart(after: entry.date)
        return Timeline(entries: [entry], policy: .after(nextDay))
    }

    /// watchOS has no configuration UI, so each habit is offered as a ready-made complication.
    func recommendations() -> [AppIntentRecommendation<SelectHabitIntent>] {
        let context = ModelContext(EmberModelContainer.shared)
        let habits = (try? HabitStore(context: context).activeHabits()) ?? []
        let perHabit = habits.map { habit in
            let intent = SelectHabitIntent()
            intent.habit = HabitEntity(habit: habit)
            // Pass the name as a plain String. An interpolated literal becomes formatted text,
            // which WidgetKit rejects with a fatal error and takes every complication with it.
            let name: String = habit.name
            return AppIntentRecommendation(intent: intent, description: name)
        }
        if perHabit.isEmpty {
            return [AppIntentRecommendation(intent: SelectHabitIntent(), description: "Habit streak")]
        }
        return perHabit
    }

    @MainActor
    private func entry(for configuration: SelectHabitIntent) -> HabitEntry {
        let store = HabitStore(context: EmberModelContainer.shared.mainContext)
        let habits = (try? store.activeHabits()) ?? []
        let chosen = habits.first { $0.id == configuration.habit?.id } ?? habits.first
        guard let habit = chosen else {
            return HabitEntry(date: .now, snapshot: nil)
        }
        let stats = habit.stats()
        let snapshot = HabitSnapshot(entity: HabitEntity(habit: habit),
                                     name: habit.name,
                                     symbolName: habit.symbolName,
                                     colorName: habit.colorName,
                                     streak: stats.current,
                                     doneToday: stats.isDoneToday)
        return HabitEntry(date: .now, snapshot: snapshot)
    }
}

struct HabitStreakWidget: Widget {
    let kind = "HabitStreakWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: SelectHabitIntent.self, provider: HabitProvider()) { entry in
            HabitWidgetView(entry: entry)
        }
        .configurationDisplayName("Habit Streak")
        .description("Your streak at a glance. Log today from the Smart Stack.")
        .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryRectangular, .accessoryInline])
    }
}

struct HabitWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: HabitEntry

    var body: some View {
        Group {
            if let snapshot = entry.snapshot {
                switch family {
                case .accessoryCircular:
                    circular(snapshot)
                case .accessoryCorner:
                    corner(snapshot)
                case .accessoryInline:
                    inline(snapshot)
                default:
                    rectangular(snapshot)
                }
            } else {
                empty
            }
        }
        .containerBackground(for: .widget) {
            Color.clear
        }
    }

    private var empty: some View {
        switch family {
        case .accessoryCircular, .accessoryCorner:
            return AnyView(Image(systemName: "flame").font(.title3))
        default:
            return AnyView(Text("Add a habit in Ember").font(.caption2))
        }
    }

    private func circular(_ snapshot: HabitSnapshot) -> some View {
        let color = HabitColor.color(named: snapshot.colorName)
        return ZStack {
            AccessoryWidgetBackground()
            Gauge(value: snapshot.doneToday ? 1 : 0) {
                Image(systemName: snapshot.symbolName)
            } currentValueLabel: {
                VStack(spacing: -2) {
                    Image(systemName: snapshot.doneToday ? "checkmark" : snapshot.symbolName)
                        .font(.system(size: 10, weight: .semibold))
                    Text("\(snapshot.streak)")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                }
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .tint(color)
        }
    }

    private func corner(_ snapshot: HabitSnapshot) -> some View {
        let color = HabitColor.color(named: snapshot.colorName)
        return Text("\(snapshot.streak)")
            .font(.system(size: 24, weight: .bold, design: .rounded))
            .foregroundStyle(color)
            .widgetLabel {
                Label(snapshot.doneToday ? "Done" : snapshot.name,
                      systemImage: snapshot.doneToday ? "checkmark" : "flame.fill")
            }
    }

    private func inline(_ snapshot: HabitSnapshot) -> some View {
        Label("\(snapshot.name) · \(snapshot.streak) days", systemImage: snapshot.doneToday ? "checkmark.circle.fill" : "flame.fill")
    }

    private func rectangular(_ snapshot: HabitSnapshot) -> some View {
        let color = HabitColor.color(named: snapshot.colorName)
        return HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Label(snapshot.name, systemImage: snapshot.symbolName)
                    .font(.headline)
                    .foregroundStyle(color)
                    .lineLimit(1)
                HStack(spacing: 3) {
                    Image(systemName: "flame.fill")
                    Text(snapshot.streak == 1 ? "1 day" : "\(snapshot.streak) days")
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
                Text(snapshot.doneToday ? "Done today" : "Not logged yet")
                    .font(.caption2)
            }
            Spacer(minLength: 0)
            if snapshot.doneToday {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(color)
            } else if let entity = snapshot.entity {
                Button(intent: LogHabitIntent(habit: entity)) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .bold))
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.circle)
                .tint(color)
            }
        }
    }
}
