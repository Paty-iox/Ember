import WidgetKit
import SwiftUI
import SwiftData
import StreakKit

/// Every habit at once: one ring segment each, then the run of perfect days once they are all done.
struct TodaySnapshot {
    struct Segment {
        var colorName: String
        var done: Bool
    }

    /// One per habit, in the order the app lists them.
    var segments: [Segment]
    var perfectStreak: Int

    var total: Int { segments.count }
    var done: Int { segments.filter(\.done).count }
    var isComplete: Bool { total > 0 && done == total }

    /// Shown in the widget gallery when there are no habits yet.
    static let placeholder = TodaySnapshot(
        segments: [Segment(colorName: "orange", done: true),
                   Segment(colorName: "teal", done: true),
                   Segment(colorName: "purple", done: false)],
        perfectStreak: 5)
}

struct TodayEntry: TimelineEntry {
    let date: Date
    /// `nil` when the user has no habits yet.
    let snapshot: TodaySnapshot?
}

struct TodayProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodayEntry {
        TodayEntry(date: .now, snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
        let entry = entry(at: .now)
        completion(entry.snapshot == nil ? placeholder(in: context) : entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
        // The second entry empties the ring at the moment the day rolls over, without waiting for a reload.
        let now = Date.now
        let nextDay = StreakPolicy.standard.nextDayStart(after: now)
        completion(Timeline(entries: [entry(at: now), entry(at: nextDay)], policy: .atEnd))
    }

    /// A fresh context each time, so the widget never shows what it read before the app last saved.
    private func entry(at date: Date) -> TodayEntry {
        let store = HabitStore(context: ModelContext(EmberModelContainer.shared))
        let habits = (try? store.activeHabits()) ?? []
        guard !habits.isEmpty else {
            return TodayEntry(date: date, snapshot: nil)
        }
        let today = store.policy.key(for: date)
        let segments = habits.map { TodaySnapshot.Segment(colorName: $0.colorName, done: $0.isDone(on: today)) }
        let stats = habits.dayStats(now: date, policy: store.policy)
        return TodayEntry(date: date, snapshot: TodaySnapshot(segments: segments, perfectStreak: stats.perfectStreak))
    }
}

struct TodayRingWidget: Widget {
    let kind = "TodayRingWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TodayProvider()) { entry in
            TodayRingWidgetView(entry: entry)
        }
        .configurationDisplayName("Today")
        .description("Every habit in one ring, then your run of perfect days.")
        .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryRectangular, .accessoryInline])
    }
}

/// A ring cut into one arc per habit. Done arcs are solid, open ones are dim.
/// Faces that tint complications drop the colours, so the difference has to read from brightness alone.
struct SegmentedRing: View {
    let segments: [TodaySnapshot.Segment]
    var lineWidth: CGFloat = 5

    var body: some View {
        let slot = 1.0 / Double(max(segments.count, 1))
        let gap = segments.count > 1 ? min(0.035, slot * 0.3) : 0
        ZStack {
            ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                Circle()
                    .trim(from: Double(index) * slot + gap / 2, to: Double(index + 1) * slot - gap / 2)
                    .stroke(HabitColor.color(named: segment.colorName).opacity(segment.done ? 1 : 0.3),
                            style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt))
                    .widgetAccentable(segment.done)
            }
        }
        .rotationEffect(.degrees(-90))
        .padding(lineWidth / 2)
    }
}

struct TodayRingWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: TodayEntry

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

    private func streakText(_ streak: Int) -> String {
        switch streak {
        case 0: return "No streak yet"
        case 1: return "1 perfect day"
        default: return "\(streak) perfect days"
        }
    }

    private func circular(_ snapshot: TodaySnapshot) -> some View {
        ZStack {
            SegmentedRing(segments: snapshot.segments)
            if snapshot.isComplete {
                VStack(spacing: -2) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.orange)
                    Text("\(snapshot.perfectStreak)")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                }
                .widgetAccentable()
            } else {
                Text("\(snapshot.done)/\(snapshot.total)")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .padding(.horizontal, 8)
            }
        }
    }

    private func corner(_ snapshot: TodaySnapshot) -> some View {
        Group {
            if snapshot.isComplete {
                Text("\(snapshot.perfectStreak)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(.orange)
                    .widgetLabel {
                        Label(snapshot.perfectStreak == 1 ? "perfect day" : "perfect days", systemImage: "flame.fill")
                    }
            } else {
                Text("\(snapshot.done)/\(snapshot.total)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.6)
                    .widgetLabel {
                        ProgressView(value: Double(snapshot.done), total: Double(snapshot.total))
                            .tint(.orange)
                    }
            }
        }
    }

    private func inline(_ snapshot: TodaySnapshot) -> some View {
        let text = snapshot.isComplete
            ? "All done · \(streakText(snapshot.perfectStreak))"
            : "\(snapshot.done) of \(snapshot.total) done"
        return Label(text, systemImage: snapshot.isComplete ? "flame.fill" : "circle.dashed")
    }

    private func rectangular(_ snapshot: TodaySnapshot) -> some View {
        HStack(spacing: 10) {
            ZStack {
                SegmentedRing(segments: snapshot.segments)
                Image(systemName: snapshot.isComplete ? "checkmark" : "flame.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.orange)
                    .widgetAccentable()
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text(snapshot.isComplete ? "All done" : "\(snapshot.done) of \(snapshot.total) done")
                    .font(.headline)
                    .lineLimit(1)
                Text(streakText(snapshot.perfectStreak))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
    }
}
