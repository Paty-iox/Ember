import SwiftUI

/// Radial burst of dots drawn with Canvas. Increment `trigger` to fire it.
struct ParticleBurstView: View {
    var trigger: Int
    var color: Color
    var particleCount: Int = 28
    var duration: Double = 0.9
    /// Seconds to wait after the trigger, so the burst lands when the ring closes.
    var delay: Double = 0

    @State private var startTime: Date?

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: startTime == nil)) { timeline in
            Canvas { context, size in
                guard let startTime else { return }
                let t = timeline.date.timeIntervalSince(startTime) / duration
                guard t >= 0, t < 1 else { return }

                let eased = 1 - pow(1 - t, 3)
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let maxRadius = min(size.width, size.height) / 2

                for index in 0..<particleCount {
                    let angle = (Double(index) / Double(particleCount)) * 2 * .pi + noise(index, 1) * 0.3
                    let speed = 0.55 + 0.45 * noise(index, 2)
                    let distance = maxRadius * (0.35 + 0.65 * speed * eased)
                    let point = CGPoint(x: center.x + cos(angle) * distance, y: center.y + sin(angle) * distance)
                    let radius = max(0.6, (1 - t) * (1.6 + 2.0 * noise(index, 3)))
                    let rect = CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)
                    context.fill(Path(ellipseIn: rect), with: .color(color.opacity(1 - t)))
                }
            }
        }
        .allowsHitTesting(false)
        .task(id: trigger) {
            guard trigger > 0 else { return }
            if delay > 0 {
                try? await Task.sleep(for: .seconds(delay))
                guard !Task.isCancelled else { return }
            }
            startTime = .now
            try? await Task.sleep(for: .seconds(duration + 0.1))
            if !Task.isCancelled {
                startTime = nil
            }
        }
    }

    /// Stable pseudo-random value in 0..<1 per particle, so each frame draws the same particle in a new place.
    private func noise(_ index: Int, _ salt: Int) -> Double {
        let value = sin(Double(index * 127 + salt * 311) * 12.9898) * 43758.5453
        return value - floor(value)
    }
}
