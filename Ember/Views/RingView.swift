import SwiftUI

/// Activity-style ring. Springs closed with a glow when progress reaches 1.
struct RingView: View {
    var progress: Double
    var color: Color
    var lineWidth: CGFloat = 6

    private var clamped: Double { min(max(progress, 0), 1) }
    private var closed: Bool { clamped >= 1 }

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: clamped)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: closed ? color.opacity(0.7) : .clear, radius: closed ? 5 : 0)
                .animation(.spring(duration: 0.8, bounce: 0.35), value: clamped)
        }
    }
}
