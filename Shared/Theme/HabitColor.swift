import SwiftUI

enum HabitColor: String, CaseIterable, Identifiable {
    case orange, red, pink, purple, indigo, blue, teal, green, yellow

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .orange: return .orange
        case .red: return .red
        case .pink: return .pink
        case .purple: return .purple
        case .indigo: return .indigo
        case .blue: return .blue
        case .teal: return .teal
        case .green: return .green
        case .yellow: return .yellow
        }
    }

    static func color(named name: String) -> Color {
        HabitColor(rawValue: name)?.color ?? .orange
    }
}

extension Habit {
    var color: Color { HabitColor.color(named: colorName) }
}

enum HabitSymbols {
    static let all: [String] = [
        "flame.fill", "figure.run", "figure.walk", "dumbbell.fill", "figure.mind.and.body",
        "bed.double.fill", "book.fill", "pencil", "brain.head.profile", "music.note",
        "drop.fill", "leaf.fill", "fork.knife", "pills.fill", "cup.and.saucer.fill",
        "sun.max.fill", "moon.stars.fill", "heart.fill", "star.fill", "bicycle"
    ]
}
