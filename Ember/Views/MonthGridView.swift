import SwiftUI
import StreakKit

/// Seven-column month. Done days are filled dots, frozen days show a snowflake, today is outlined.
struct MonthGridView: View {
    let grid: MonthGrid
    let completed: Set<DayKey>
    var frozen: Set<DayKey> = []
    let today: DayKey
    let color: Color
    var onTap: (DayKey) -> Void = { _ in }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 3), count: 7)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 3) {
            ForEach(Array(grid.weekdaySymbols.enumerated()), id: \.offset) { item in
                Text(item.element)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            ForEach(Array(grid.rows.joined().enumerated()), id: \.offset) { item in
                if let day = item.element {
                    DayCell(day: day,
                            isDone: completed.contains(day),
                            isFrozen: frozen.contains(day),
                            isToday: day == today,
                            isFuture: day > today,
                            color: color)
                        .onTapGesture { onTap(day) }
                } else {
                    Color.clear
                        .aspectRatio(1, contentMode: .fit)
                }
            }
        }
    }
}

private struct DayCell: View {
    let day: DayKey
    let isDone: Bool
    let isFrozen: Bool
    let isToday: Bool
    let isFuture: Bool
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .fill(isDone ? color : Color.white.opacity(0.08))
            if isToday {
                Circle()
                    .strokeBorder(color, lineWidth: 1.5)
            }
            if isFrozen && !isDone {
                Image(systemName: "snowflake")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.cyan)
                    .accessibilityLabel("\(day.day), frozen")
            } else {
                Text("\(day.day)")
                    .font(.system(size: 8, weight: isDone ? .bold : .regular))
                    .foregroundStyle(isDone ? Color.black : (isFuture ? Color.secondary : Color.primary))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .opacity(isFuture ? 0.35 : 1)
        .contentShape(Rectangle())
    }
}
