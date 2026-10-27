import SwiftUI
import SwiftData
import Combine
import StreakKit

struct TodayView: View {
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.sortOrder)
    private var habits: [Habit]

    @State private var showingForm = false
    @State private var today = StreakPolicy.standard.key(for: .now)

    var body: some View {
        NavigationStack {
            List {
                if !habits.isEmpty {
                    TodaySummaryView(habits: habits, today: today)
                        .listRowBackground(Color.clear)
                }
                ForEach(habits) { habit in
                    HabitRow(habit: habit, today: today)
                }
            }
            .navigationTitle("Ember")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingForm = true
                    } label: {
                        Label("Add habit", systemImage: "plus")
                    }
                }
            }
            .overlay {
                if habits.isEmpty {
                    ContentUnavailableView {
                        Label("No habits yet", systemImage: "flame")
                    } description: {
                        Text("Add one to start a streak.")
                    } actions: {
                        Button("Add habit") { showingForm = true }
                    }
                }
            }
            .sheet(isPresented: $showingForm) {
                HabitFormView(habit: nil)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            today = StreakPolicy.standard.key(for: .now)
        }
    }
}
