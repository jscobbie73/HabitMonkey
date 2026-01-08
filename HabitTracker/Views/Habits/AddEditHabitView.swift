import SwiftUI
import SwiftData

struct AddEditHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var notificationManager: NotificationManager

    let habit: Habit?

    @State private var name: String = ""
    @State private var daysPerWeek: Int = 7
    @State private var goalLengthInDays: Int = 30
    @State private var selectedColor: String = AppConstants.habitColors[0]
    @State private var selectedIcon: String = AppConstants.habitIcons[0]
    @State private var reminderEnabled: Bool = false
    @State private var reminderTime: Date = Date()
    @State private var showingIconPicker: Bool = false

    var isEditing: Bool { habit != nil }

    init(habit: Habit? = nil) {
        self.habit = habit
    }

    var body: some View {
        Form {
            Section("Habit Details") {
                TextField("Habit name", text: $name)
                    .textInputAutocapitalization(.words)
            }

            Section("Frequency") {
                FrequencyPicker(daysPerWeek: $daysPerWeek)
            }

            Section("Duration") {
                DurationPicker(goalLengthInDays: $goalLengthInDays)
            }

            Section("Customization") {
                // Color Picker
                VStack(alignment: .leading, spacing: 8) {
                    Text("Color")
                        .font(.headline)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(AppConstants.habitColors, id: \.self) { color in
                                ColorButton(
                                    color: color,
                                    isSelected: selectedColor == color
                                ) {
                                    selectedColor = color
                                }
                            }
                        }
                    }
                }

                // Icon Picker
                VStack(alignment: .leading, spacing: 8) {
                    Text("Icon")
                        .font(.headline)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(AppConstants.habitIcons, id: \.self) { icon in
                                IconButton(
                                    icon: icon,
                                    color: selectedColor,
                                    isSelected: selectedIcon == icon
                                ) {
                                    selectedIcon = icon
                                }
                            }
                        }
                    }
                }
            }

            Section {
                Toggle("Enable Reminder", isOn: $reminderEnabled)

                if reminderEnabled {
                    DatePicker(
                        "Reminder Time",
                        selection: $reminderTime,
                        displayedComponents: .hourAndMinute
                    )
                }
            } header: {
                Text("Reminders")
            } footer: {
                if reminderEnabled {
                    Text("You'll receive a daily reminder at \(reminderTime.formatted(date: .omitted, time: .shortened))")
                }
            }
        }
        .navigationTitle(isEditing ? "Edit Habit" : "New Habit")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }

            ToolbarItem(placement: .confirmationAction) {
                Button(isEditing ? "Save" : "Add") {
                    saveHabit()
                }
                .disabled(name.isEmpty)
            }
        }
        .onAppear {
            if let habit = habit {
                name = habit.name
                daysPerWeek = habit.daysPerWeek
                goalLengthInDays = habit.goalLengthInDays
                selectedColor = habit.color
                selectedIcon = habit.icon ?? AppConstants.habitIcons[0]
                reminderEnabled = habit.reminderEnabled
                reminderTime = habit.reminderTime ?? Date()
            }
        }
    }

    private func saveHabit() {
        if let habit = habit {
            // Edit existing habit
            habit.name = name
            habit.daysPerWeek = daysPerWeek
            habit.goalLengthInDays = goalLengthInDays
            habit.color = selectedColor
            habit.icon = selectedIcon
            habit.reminderEnabled = reminderEnabled
            habit.reminderTime = reminderEnabled ? reminderTime : nil

            if reminderEnabled {
                Task {
                    try? await notificationManager.scheduleNotification(for: habit)
                }
            } else {
                notificationManager.cancelNotification(for: habit)
            }
        } else {
            // Create new habit
            let newHabit = Habit(
                name: name,
                daysPerWeek: daysPerWeek,
                goalLengthInDays: goalLengthInDays
            )
            newHabit.color = selectedColor
            newHabit.icon = selectedIcon
            newHabit.reminderEnabled = reminderEnabled
            newHabit.reminderTime = reminderEnabled ? reminderTime : nil

            modelContext.insert(newHabit)

            if reminderEnabled {
                Task {
                    if notificationManager.authorizationStatus != .authorized {
                        try? await notificationManager.requestAuthorization()
                    }
                    try? await notificationManager.scheduleNotification(for: newHabit)
                }
            }
        }

        dismiss()
    }
}

struct ColorButton: View {
    let color: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color(hex: color) ?? .blue)
                    .frame(width: 44, height: 44)

                if isSelected {
                    Circle()
                        .stroke(Color.primary, lineWidth: 3)
                        .frame(width: 44, height: 44)

                    Image(systemName: "checkmark")
                        .foregroundStyle(.white)
                        .fontWeight(.bold)
                }
            }
        }
    }
}

struct IconButton: View {
    let icon: String
    let color: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: color)?.opacity(0.2) ?? .blue.opacity(0.2))
                    .frame(width: 50, height: 50)

                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(Color(hex: color) ?? .blue)

                if isSelected {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: color) ?? .blue, lineWidth: 3)
                        .frame(width: 50, height: 50)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        AddEditHabitView()
            .modelContainer(ModelContainer.preview)
            .environmentObject(NotificationManager())
    }
}
