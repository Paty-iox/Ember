import SwiftUI
import StreakKit

/// The Activity-style "all rings closed" header.
struct TodaySummaryView: View {
    let habits: [Habit]
    let today: DayKey

    @State private var burst = 0

    private var doneCount: Int {
        habits.filter { $0.isDone(on: today) }.count
    }

    var body: some View {
        let total = habits.count
        let progress = total == 0 ? 0 : Double(doneCount) / Double(total)
        let complete = total > 0 && doneCount == total

        HStack(spacing: 10) {
            ZStack {
                RingView(progress: progress, color: .orange, lineWidth: 6)
                Image(systemName: complete ? "checkmark" : "flame.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.orange)
                    .contentTransition(.symbolEffect(.replace))
            }
            .frame(width: 46, height: 46)
            .overlay {
                ParticleBurstView(trigger: burst, color: .orange, particleCount: 36, duration: 1.0)
                    .frame(width: 110, height: 110)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(complete ? "All done" : "\(doneCount) of \(total) done")
                    .font(.headline)
                Text(complete ? "Rings closed. See you tomorrow." : "Tap a ring to log it.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .sensoryFeedback(.success, trigger: burst)
        .onChange(of: doneCount) { oldValue, newValue in
            if total > 0, newValue == total, oldValue < newValue {
                burst += 1
            }
        }
    }
}
