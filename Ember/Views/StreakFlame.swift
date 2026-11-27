import SwiftUI
import StreakKit

/// How the flame looks at each stage of a streak. Colours run from the hot base to the tip.
struct FlameStyle {
    let colors: [Color]
    let scale: CGFloat
    let glow: Color
    let glowRadius: CGFloat
    let breathes: Bool

    init(tier: FlameTier, isFrozen: Bool = false) {
        let base: (colors: [Color], scale: CGFloat, glow: Color, radius: CGFloat, breathes: Bool)
        switch tier {
        case .none:
            base = ([Color.gray.opacity(0.75), Color.gray.opacity(0.45)], 0.85, .clear, 0, false)
        case .spark:
            base = ([.yellow, .orange], 0.88, .clear, 0, false)
        case .ember:
            base = ([.yellow, .orange, Color(red: 1.0, green: 0.36, blue: 0.10)], 0.96, .clear, 0, false)
        case .flame:
            base = ([.yellow, .orange, .red], 1.06, Color.orange.opacity(0.6), 2, true)
        case .blaze:
            base = ([Color(red: 1.0, green: 0.95, blue: 0.6), .orange, .red, Color(red: 0.75, green: 0.05, blue: 0.25)], 1.16, Color.red.opacity(0.75), 3, true)
        case .inferno:
            base = ([Color(red: 1.0, green: 0.95, blue: 0.7), Color(red: 1.0, green: 0.3, blue: 0.62), Color(red: 0.62, green: 0.32, blue: 1.0)], 1.24, Color.pink.opacity(0.8), 4, true)
        }
        if isFrozen && tier != .none {
            colors = [.white, .cyan, Color(red: 0.25, green: 0.6, blue: 1.0)]
            scale = base.scale
            glow = Color.cyan.opacity(0.55)
            glowRadius = max(2, base.radius)
            breathes = false
        } else {
            colors = base.colors
            scale = base.scale
            glow = base.glow
            glowRadius = base.radius
            breathes = base.breathes
        }
    }

    var gradient: LinearGradient {
        LinearGradient(colors: colors, startPoint: .bottom, endPoint: .top)
    }

    /// Confetti colours that match this flame.
    var palette: [Color] {
        colors.count >= 3 ? colors : colors + [.orange]
    }

    /// Saturated colours for the celebration backdrop. The pale core colour is left out
    /// because a near-white patch reads as grey behind the text.
    var backdrop: [Color] {
        colors.count > 2 ? Array(colors.dropFirst()) : colors
    }
}

/// A slow stretch from the base, like a flame drawing air. Scale only, so the flame never dims.
private struct Flicker: ViewModifier {
    let isActive: Bool

    func body(content: Content) -> some View {
        if isActive {
            content.phaseAnimator([false, true]) { view, lifted in
                view.scaleEffect(x: lifted ? 0.95 : 1.0, y: lifted ? 1.09 : 1.0, anchor: .bottom)
            } animation: { _ in
                .easeInOut(duration: 0.8)
            }
        } else {
            content
        }
    }
}

/// The streak flame. It grows and changes colour with the streak, flickers once it reaches a week,
/// turns grey at zero and icy while a freeze is holding the streak.
struct StreakFlame: View {
    let streak: Int
    var isFrozen: Bool = false
    var size: CGFloat = 12
    /// Increment to make the flame bounce once.
    var bounce: Int = 0

    var body: some View {
        let style = FlameStyle(tier: FlameTier(streak: streak), isFrozen: isFrozen)
        Image(systemName: "flame.fill")
            .font(.system(size: size * style.scale, weight: .bold))
            .foregroundStyle(style.gradient)
            .shadow(color: style.glow, radius: style.glowRadius)
            .symbolEffect(.bounce, value: bounce)
            .modifier(Flicker(isActive: style.breathes))
            .overlay(alignment: .bottomTrailing) {
                if isFrozen && size >= 20 {
                    Image(systemName: "snowflake")
                        .font(.system(size: size * 0.4, weight: .bold))
                        .foregroundStyle(.white)
                        .offset(x: size * 0.18, y: size * 0.05)
                }
            }
            .accessibilityHidden(true)
    }
}
