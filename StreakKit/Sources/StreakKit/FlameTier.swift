import Foundation

/// How far the streak flame has grown. Every tier from `ember` up starts on a milestone day,
/// so the flame changes at the same moment the celebration plays.
public enum FlameTier: Int, CaseIterable, Comparable, Sendable {
    case none, spark, ember, flame, blaze, inferno

    public init(streak: Int) {
        switch streak {
        case ..<1: self = .none
        case 1..<3: self = .spark
        case 3..<7: self = .ember
        case 7..<30: self = .flame
        case 30..<100: self = .blaze
        default: self = .inferno
        }
    }

    /// The streak length at which this tier begins.
    public var threshold: Int {
        switch self {
        case .none: return 0
        case .spark: return 1
        case .ember: return 3
        case .flame: return 7
        case .blaze: return 30
        case .inferno: return 100
        }
    }

    public static func < (lhs: FlameTier, rhs: FlameTier) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
