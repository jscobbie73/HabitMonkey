import SwiftUI
import SwiftData

struct HabitDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @EnvironmentObject var notificationManager: NotificationManager

    let habit: Habit

    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    @State private var streak: Int = 0
    @State private var completionRate: Double = 0.0

    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                // iPad: Side-by-side layout
                HStack(spacing: 20) {
                    VStack {
                        habitInfoSection
                    }
                    .frame(maxWidth: 400)

                    Divider()

                    ScrollView {
                        VStack(spacing: 20) {
                            progressSection
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding()
            } else {
                // iPhone: Vertical scroll
                ScrollView {
                    VStack(spacing: 20) {
                        habitInfoSection
                        Divider()
                        progressSection
                    }
                    .padding()
                }
            }
        }
        .navigationTitle(habit.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        showingEditSheet = true
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }

                    Button(role: .destructive) {
                        showingDeleteAlert = true
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            NavigationStack {
                AddEditHabitView(habit: habit)
            }
        }
        .alert("Delete Habit", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteHabit()
            }
        } message: {
            Text("Are you sure you want to delete '\(habit.name)'? This action cannot be undone.")
        }
        .onAppear {
            calculateStats()
        }
    }

    private var habitInfoSection: some View {
        VStack(spacing: 20) {
            // Icon and Color
            ZStack {
                Circle()
                    .fill(Color(hex: habit.color) ?? .blue)
                    .frame(width: 100, height: 100)

                if let icon = habit.icon {
                    Image(systemName: icon)
                        .font(.system(size: 50))
                        .foregroundStyle(.white)
                }
            }

            // Basic Info
            VStack(spacing: 12) {
                InfoRow(
                    label: "Frequency",
                    value: "\(habit.daysPerWeek) days per week",
                    icon: "calendar"
                )

                InfoRow(
                    label: "Goal Length",
                    value: "\(habit.goalLengthInDays) days",
                    icon: "target"
                )

                InfoRow(
                    label: "Start Date",
                    value: habit.startDate.formatted(date: .abbreviated, time: .omitted),
                    icon: "calendar.badge.clock"
                )

                InfoRow(
                    label: "End Date",
                    value: habit.endDate.formatted(date: .abbreviated, time: .omitted),
                    icon: "flag.checkered"
                )

                if habit.reminderEnabled, let reminderTime = habit.reminderTime {
                    InfoRow(
                        label: "Reminder",
                        value: reminderTime.formatted(date: .omitted, time: .shortened),
                        icon: "bell.fill"
                    )
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)

            // Quick Stats
            HStack(spacing: 16) {
                StatCard(
                    title: "Streak",
                    value: "\(streak)",
                    icon: "flame.fill",
                    color: .orange
                )

                StatCard(
                    title: "Completion",
                    value: "\(Int(completionRate * 100))%",
                    icon: "chart.bar.fill",
                    color: .green
                )

                StatCard(
                    title: "Total",
                    value: "\(habit.completions.count)",
                    icon: "checkmark.circle.fill",
                    color: .blue
                )
            }
        }
    }

    private var progressSection: some View {
        VStack(spacing: 20) {
            // Weekly Chart
            WeeklyProgressView(habit: habit)

            // Calendar Grid (last 30 days)
            CalendarGridView(habit: habit, days: 30)
        }
    }

    private func calculateStats() {
        streak = AnalyticsService.calculateStreak(for: habit)
        completionRate = AnalyticsService.calculateCompletionRate(for: habit)
    }

    private func deleteHabit() {
        notificationManager.cancelNotification(for: habit)
        modelContext.delete(habit)
        dismiss()
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        HStack {
            Label(label, systemImage: icon)
                .foregroundStyle(.secondary)
                .frame(width: 140, alignment: .leading)

            Spacer()

            Text(value)
                .fontWeight(.medium)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.title2)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct WeeklyProgressView: View {
    let habit: Habit
    @State private var weeklyData: [CompletionData] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Last 7 Days")
                .font(.headline)

            HStack(spacing: 8) {
                ForEach(weeklyData) { data in
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(data.completed ? Color.green : Color.gray.opacity(0.2))
                            .frame(height: 60)

                        Text(data.date.formatted(.dateTime.weekday(.narrow)))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .onAppear {
            weeklyData = AnalyticsService.getWeeklyCompletionData(for: habit)
        }
    }
}

struct CalendarGridView: View {
    let habit: Habit
    let days: Int
    @State private var completionData: [CompletionData] = []

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Last \(days) Days")
                .font(.headline)

            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(completionData) { data in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(data.completed ? Color.green : Color.gray.opacity(0.2))
                        .frame(height: 30)
                        .overlay(
                            Text(Calendar.current.component(.day, from: data.date).description)
                                .font(.caption2)
                                .foregroundStyle(data.completed ? .white : .secondary)
                        )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .onAppear {
            completionData = AnalyticsService.getCompletionData(for: habit, lastDays: days)
        }
    }
}

#Preview {
    NavigationStack {
        HabitDetailView(habit: Habit(name: "Morning Meditation", daysPerWeek: 7, goalLengthInDays: 30))
            .modelContainer(ModelContainer.preview)
            .environmentObject(NotificationManager())
    }
}
