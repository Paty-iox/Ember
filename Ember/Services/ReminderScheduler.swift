import Foundation
import UserNotifications
import StreakKit

/// Local "don't break the streak" reminders. One pending request per habit.
enum ReminderScheduler {
    static func identifier(for habit: Habit) -> String {
        "reminder-\(habit.id.uuidString)"
    }

    static func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    static func cancel(identifiers: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    /// Plans the next reminder per habit: tomorrow if today is already logged,
    /// otherwise today if the reminder time is still ahead.
    static func reschedule(habits: [Habit], now: Date = .now, policy: StreakPolicy = .standard) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: habits.map(identifier(for:)))

        for habit in habits where !habit.isArchived {
            guard let hour = habit.reminderHour, let minute = habit.reminderMinute else { continue }
            let today = policy.key(for: now)
            let stats = habit.stats(now: now, policy: policy)

            var day = stats.isDoneToday ? policy.key(today, byAdding: 1) : today
            var fireDate = fireDate(day: day, hour: hour, minute: minute, policy: policy)
            if fireDate <= now {
                day = policy.key(day, byAdding: 1)
                fireDate = self.fireDate(day: day, hour: hour, minute: minute, policy: policy)
            }

            let content = UNMutableNotificationContent()
            content.title = habit.name
            content.body = stats.current > 0 ? "Keep your \(stats.current)-day streak alive." : "Start a streak today."
            content.sound = .default

            let components = policy.calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: identifier(for: habit), content: content, trigger: trigger)
            try? await center.add(request)
        }
    }

    private static func fireDate(day: DayKey, hour: Int, minute: Int, policy: StreakPolicy) -> Date {
        let midnight = policy.date(for: day)
        return policy.calendar.date(bySettingHour: hour, minute: minute, second: 0, of: midnight) ?? midnight
    }
}
