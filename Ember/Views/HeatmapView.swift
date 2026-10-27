import SwiftUI
import StreakKit

/// GitHub-style grid: one column per week, rows are weekdays.
struct HeatmapView: View {
    let grid: HeatmapGrid
    let completed: Set<DayKey>
    let color: Color
    var cellSize: CGFloat = 10

    var body: some View {
        Grid(horizontalSpacing: 2, verticalSpacing: 2) {
            ForEach(0..<7, id: \.self) { weekday in
                GridRow {
                    ForEach(Array(grid.weeks.enumerated()), id: \.offset) { week in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(fill(for: week.element[weekday]))
                            .frame(width: cellSize, height: cellSize)
                    }
                }
            }
        }
    }

    private func fill(for day: DayKey) -> Color {
        if day > grid.today { return Color.white.opacity(0.03) }
        if completed.contains(day) { return color }
        return Color.white.opacity(0.1)
    }
}
