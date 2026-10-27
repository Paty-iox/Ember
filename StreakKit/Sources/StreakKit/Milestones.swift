import Foundation

/// Streak lengths that earn a celebration.
public enum Milestones {
    public static let thresholds: [Int] = [3, 7, 14, 21, 30, 50, 75, 100, 150, 200, 250, 300, 365, 500, 730, 1000]

    public static func isMilestone(_ streak: Int) -> Bool {
        if thresholds.contains(streak) { return true }
        return streak > 1000 && streak % 365 == 0
    }

    /// The next milestone strictly after `streak`.
    public static func next(after streak: Int) -> Int {
        if let next = thresholds.first(where: { $0 > streak }) { return next }
        return (streak / 365 + 1) * 365
    }

    public static func title(for streak: Int) -> String {
        switch streak {
        case 3: return "Three days!"
        case 7: return "One week!"
        case 14: return "Two weeks!"
        case 21: return "Three weeks!"
        case 30: return "One month!"
        case 50: return "Fifty days!"
        case 100: return "One hundred!"
        case 365: return "One year!"
        case 730: return "Two years!"
        case 1000: return "One thousand!"
        default: return "\(streak) days!"
        }
    }
}
