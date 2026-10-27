import SwiftUI
import StreakKit

/// Full-screen milestone moment: the count rolls up, the flame bounces, confetti bursts.
struct CelebrationView: View {
    let celebration: Celebration
    var onDismiss: () -> Void

    @State private var shown = false
    @State private var count = 0
    @State private var burst = 0

    private var color: Color { HabitColor.color(named: celebration.colorName) }

    var body: some View {
        ZStack {
            Rectangle()
                .fill(.black.opacity(0.88))
                .ignoresSafeArea()

            ParticleBurstView(trigger: burst, color: color, particleCount: 70, duration: 1.6)
                .frame(width: 260, height: 260)

            VStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.orange.gradient)
                    .symbolEffect(.bounce, value: burst)
                    .scaleEffect(shown ? 1 : 0.2)

                Text("\(count)")
                    .font(.system(size: 54, weight: .black, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(count)))
                    .foregroundStyle(.white)

                Text(Milestones.title(for: celebration.streak))
                    .font(.headline)
                    .foregroundStyle(color)

                Text("day streak · \(celebration.habitName)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .opacity(shown ? 1 : 0)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onDismiss)
        .sensoryFeedback(.success, trigger: burst)
        .task {
            withAnimation(.spring(duration: 0.5, bounce: 0.45)) { shown = true }
            let start = max(0, celebration.streak - 6)
            count = start
            for value in (start + 1)...celebration.streak {
                try? await Task.sleep(for: .milliseconds(110))
                withAnimation(.snappy(duration: 0.2)) { count = value }
            }
            burst += 1
            try? await Task.sleep(for: .seconds(3.5))
            onDismiss()
        }
    }
}
