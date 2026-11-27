import SwiftUI
import StreakKit

/// Full-screen milestone moment. The flame springs in showing yesterday's count, the count ticks
/// over to today's, and confetti fires. The colours and the amount of confetti follow the flame's tier.
struct CelebrationView: View {
    let celebration: Celebration
    var onDismiss: () -> Void

    @State private var shown = false
    @State private var count: Int
    @State private var landed = 0

    init(celebration: Celebration, onDismiss: @escaping () -> Void) {
        self.celebration = celebration
        self.onDismiss = onDismiss
        _count = State(initialValue: max(0, celebration.streak - 1))
    }

    private var tier: FlameTier { FlameTier(streak: celebration.streak) }
    private var style: FlameStyle { FlameStyle(tier: tier) }

    private var confettiCount: Int {
        switch tier {
        case .none, .spark, .ember: return 45
        case .flame: return 70
        case .blaze: return 100
        case .inferno: return 140
        }
    }

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            CelebrationBackdrop(palette: style.backdrop)
                .opacity(shown ? 1 : 0)

            ConfettiView(trigger: landed,
                         palette: style.palette + [.white, HabitColor.color(named: celebration.colorName)],
                         count: confettiCount)
                .ignoresSafeArea()

            VStack(spacing: 2) {
                StreakFlame(streak: celebration.streak, size: 40, bounce: landed)
                    .scaleEffect(shown ? 1 : 0.2)

                Text("\(count)")
                    .font(.system(size: 54, weight: .black, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(count)))
                    .foregroundStyle(.white)
                    .keyframeAnimator(initialValue: 1.0, trigger: landed) { content, scale in
                        content.scaleEffect(scale)
                    } keyframes: { _ in
                        KeyframeTrack {
                            SpringKeyframe(1.3, duration: 0.12, spring: .snappy)
                            SpringKeyframe(1.0, duration: 0.5, spring: .bouncy)
                        }
                    }
                    .scaleEffect(shown ? 1 : 0.4)
                    .offset(y: shown ? 0 : 18)

                Text(Milestones.title(for: celebration.streak))
                    .font(.headline)
                    .foregroundStyle(.white)

                Text("day streak · \(celebration.habitName)")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .shadow(color: .black.opacity(0.55), radius: 5)
            .opacity(shown ? 1 : 0)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onDismiss)
        .task {
            Haptics.milestoneStart()
            withAnimation(.spring(duration: 0.55, bounce: 0.45)) { shown = true }
            try? await Task.sleep(for: .milliseconds(850))
            guard !Task.isCancelled else { return }

            withAnimation(.snappy(duration: 0.25)) { count = celebration.streak }
            landed += 1
            Haptics.milestoneLanded(big: tier >= .blaze)

            try? await Task.sleep(for: .seconds(3.6))
            guard !Task.isCancelled else { return }
            onDismiss()
        }
    }
}
