import SwiftUI
import SwiftData
import StreakKit

/// Add or edit a habit. Pass `nil` to create one.
struct HabitFormView: View {
    let habit: Habit?
    var onDelete: () -> Void = {}

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var symbolName = "flame.fill"
    @State private var colorName = HabitColor.orange.rawValue
    @State private var reminderEnabled = false
    @State private var reminderTime = Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: .now) ?? .now
    @State private var confirmingDelete = false

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private let pickerColumns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 5)

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                }

                Section("Icon") {
                    LazyVGrid(columns: pickerColumns, spacing: 6) {
                        ForEach(HabitSymbols.all, id: \.self) { symbol in
                            Button {
                                symbolName = symbol
                            } label: {
                                Image(systemName: symbol)
                                    .font(.system(size: 14))
                                    .frame(width: 28, height: 28)
                                    .background(symbolName == symbol ? HabitColor.color(named: colorName).opacity(0.4) : Color.clear, in: Circle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Section("Colour") {
                    LazyVGrid(columns: pickerColumns, spacing: 6) {
                        ForEach(HabitColor.allCases) { option in
                            Button {
                                colorName = option.rawValue
                            } label: {
                                Circle()
                                    .fill(option.color)
                                    .frame(width: 22, height: 22)
                                    .overlay {
                                        if option.rawValue == colorName {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundStyle(.black)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Section("Reminder") {
                    Toggle("Remind me", isOn: $reminderEnabled)
                    if reminderEnabled {
                        DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    }
                }

                Section {
                    Button(action: save) {
                        Label(habit == nil ? "Add habit" : "Save", systemImage: "checkmark")
                    }
                    .disabled(trimmedName.isEmpty)
                }

                if habit != nil {
                    Section {
                        Button(role: .destructive) {
                            confirmingDelete = true
                        } label: {
                            Label("Delete habit", systemImage: "trash")
                        }
                    }
                }
            }
            .navigationTitle(habit == nil ? "New habit" : "Edit habit")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .confirmationDialog("Delete this habit and its history?", isPresented: $confirmingDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive, action: deleteHabit)
                Button("Keep", role: .cancel) {}
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        guard let habit else { return }
        name = habit.name
        symbolName = habit.symbolName
        colorName = habit.colorName
        if let hour = habit.reminderHour, let minute = habit.reminderMinute {
            reminderEnabled = true
            reminderTime = Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? reminderTime
        }
    }

    private func save() {
        let store = HabitStore(context: context)
        let components = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)

        let target: Habit
        if let habit {
            target = habit
        } else {
            target = Habit(name: trimmedName, sortOrder: store.nextSortOrder())
            context.insert(target)
        }
        target.name = trimmedName
        target.symbolName = symbolName
        target.colorName = colorName
        target.reminderHour = reminderEnabled ? components.hour : nil
        target.reminderMinute = reminderEnabled ? components.minute : nil
        store.save()

        let wantsReminder = reminderEnabled
        Task {
            if wantsReminder {
                _ = await ReminderScheduler.requestAuthorization()
            }
            await ReminderScheduler.reschedule(habits: [target])
        }
        dismiss()
    }

    private func deleteHabit() {
        guard let habit else { return }
        ReminderScheduler.cancel(identifiers: [ReminderScheduler.identifier(for: habit)])
        HabitStore(context: context).delete(habit)
        dismiss()
        onDelete()
    }
}
