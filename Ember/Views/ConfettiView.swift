import SwiftUI

/// Paper confetti: pieces launch upward in a fan, spin, flutter and fall under gravity.
/// Increment `trigger` to fire it.
struct ConfettiView: View {
    var trigger: Int
    var palette: [Color]
    var count: Int = 70
    var duration: Double = 2.8

    @State private var startTime: Date?

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: startTime == nil)) { timeline in
            Canvas { context, size in
                guard let startTime, !palette.isEmpty else { return }
                let t = timeline.date.timeIntervalSince(startTime)
                guard t >= 0, t < duration else { return }

                let origin = CGPoint(x: size.width / 2, y: size.height * 0.60)
                let gravity = size.height * 1.5
                let fade = max(0, min(1, (duration - t) / 0.6))

                for index in 0..<count {
                    let n1 = noise(index, 1), n2 = noise(index, 2), n3 = noise(index, 3), n4 = noise(index, 4)
                    let life = t - n4 * 0.25
                    guard life > 0 else { continue }

                    let angle = -Double.pi / 2 + (n1 - 0.5) * 2.2
                    let speed = size.height * (0.75 + 0.75 * n2)
                    let x = origin.x + cos(angle) * speed * life * 0.55
                    let y = origin.y + sin(angle) * speed * life + 0.5 * gravity * life * life
                    guard y < size.height + 12 else { continue }

                    let width = 3.0 + 3.0 * n3
                    let height = 1.8 + 2.2 * n1
                    let spin = life * (4 + 8 * n2) * (index.isMultiple(of: 2) ? 1 : -1)
                    let flutter = abs(cos(life * (5 + 6 * n3)))

                    var piece = context
                    piece.translateBy(x: x, y: y)
                    piece.rotate(by: .radians(spin))
                    piece.opacity = fade
                    let color = palette[index % palette.count]
                    if index.isMultiple(of: 4) {
                        piece.fill(Path(ellipseIn: CGRect(x: -width / 2, y: -width / 2, width: width, height: width)), with: .color(color))
                    } else {
                        let h = max(0.6, height * flutter)
                        piece.fill(Path(roundedRect: CGRect(x: -width / 2, y: -h / 2, width: width, height: h), cornerRadius: 0.6), with: .color(color))
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .task(id: trigger) {
            guard trigger > 0 else { return }
            startTime = .now
            try? await Task.sleep(for: .seconds(duration + 0.1))
            if !Task.isCancelled {
                startTime = nil
            }
        }
    }

    /// Stable pseudo-random value in 0..<1 per piece, so every frame draws the same piece further along.
    private func noise(_ index: Int, _ salt: Int) -> Double {
        let value = sin(Double(index * 127 + salt * 311) * 12.9898) * 43758.5453
        return value - floor(value)
    }
}

/// Slowly shifting colour behind a celebration.
struct CelebrationBackdrop: View {
    let palette: [Color]

    var body: some View {
        let hot = palette.first ?? .orange
        let mid = palette.count > 1 ? palette[1] : hot
        let deep = palette.last ?? hot
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            let dx = Float(sin(t * 1.3) * 0.16)
            let dy = Float(cos(t * 1.1) * 0.16)
            MeshGradient(
                width: 3,
                height: 3,
                points: [
                    SIMD2<Float>(0, 0), SIMD2<Float>(0.5, 0), SIMD2<Float>(1, 0),
                    SIMD2<Float>(0, 0.5), SIMD2<Float>(0.5 + dx, 0.55 + dy), SIMD2<Float>(1, 0.5),
                    SIMD2<Float>(0, 1), SIMD2<Float>(0.5, 1), SIMD2<Float>(1, 1)
                ],
                colors: [
                    .black, deep.opacity(0.4), .black,
                    deep.opacity(0.5), mid.opacity(0.7), deep.opacity(0.5),
                    .black, hot.opacity(0.4), .black
                ]
            )
        }
        .overlay(Color.black.opacity(0.3))
        .ignoresSafeArea()
    }
}
