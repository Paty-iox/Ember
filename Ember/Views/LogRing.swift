import SwiftUI

/// The tap target for logging a habit. Closing it plays a short choreography:
/// the ring dips, sweeps round, the tick draws itself, then it pops with a glow.
struct LogRing: View {
    let isDone: Bool
    let symbolName: String
    let color: Color
    var lineWidth: CGFloat = 4
    var symbolSize: CGFloat = 12
    /// Increment to play the close choreography. Resting and finished poses are identical,
    /// so the ring looks right whether or not the animation has ever run.
    var celebrate: Int = 0

    private struct Pose {
        var scale = 1.0
        var sweep = 1.0
        var check = 1.0
        var glow = 0.0
    }

    var body: some View {
        KeyframeAnimator(initialValue: Pose(), trigger: celebrate) { pose in
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: lineWidth)

                Circle()
                    .trim(from: 0, to: isDone ? pose.sweep : 0)
                    .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .shadow(color: color.opacity(isDone ? 0.5 + 0.5 * pose.glow : 0),
                            radius: isDone ? 4 + 9 * pose.glow : 0)
                    // A fully retracted arc with round caps can leave a dot behind, so hide it when open.
                    .opacity(isDone ? 1 : 0)

                if isDone {
                    CheckShape()
                        .trim(from: 0, to: pose.check)
                        .stroke(color, style: StrokeStyle(lineWidth: max(2.4, lineWidth * 0.62), lineCap: .round, lineJoin: .round))
                } else {
                    Image(systemName: symbolName)
                        .font(.system(size: symbolSize, weight: .bold))
                        .foregroundStyle(color)
                        .transition(.scale(scale: 0.4).combined(with: .opacity))
                }
            }
            .scaleEffect(pose.scale)
        } keyframes: { _ in
            KeyframeTrack(\.scale) {
                CubicKeyframe(0.86, duration: 0.10)
                CubicKeyframe(1.0, duration: 0.32)
                SpringKeyframe(1.16, duration: 0.14, spring: .snappy)
                SpringKeyframe(1.0, duration: 0.42, spring: .bouncy)
            }
            KeyframeTrack(\.sweep) {
                MoveKeyframe(0)
                LinearKeyframe(0, duration: 0.08)
                CubicKeyframe(1.0, duration: 0.40)
            }
            KeyframeTrack(\.check) {
                MoveKeyframe(0)
                LinearKeyframe(0, duration: 0.42)
                CubicKeyframe(1.0, duration: 0.24)
            }
            KeyframeTrack(\.glow) {
                LinearKeyframe(0, duration: 0.44)
                CubicKeyframe(1.0, duration: 0.12)
                CubicKeyframe(0, duration: 0.55)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: isDone)
    }
}

/// A tick drawn as a path so it can be stroked on progressively.
struct CheckShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.30, y: rect.minY + rect.height * 0.52))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.44, y: rect.minY + rect.height * 0.66))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.71, y: rect.minY + rect.height * 0.36))
        return path
    }
}
