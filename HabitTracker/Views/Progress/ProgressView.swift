import SwiftUI
import SwiftData

struct ProgressView: View {
    @Query(sort: \Habit.createdAt, order: .reverse) private var habits: [Habit]
    @State private var overallStats: OverallStats?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let stats = overallStats {
                    // Overall Statistics
                    overallStatsSection(stats)
                }

                if !habits.isEmpty {
                    // Individual Habit Charts
                    ForEach(habits) { habit in
                        CompletionChartView(habit: habit)
                    }

                    // Heatmaps
                    ForEach(habits) { habit in
                        CalendarHeatmapView(habit: habit)
                    }

                    // Habits Leaderboard
                    habitsLeaderboardSection
                } else {
                    emptyStateView
                }
            }
            .padding()
        }
        .navigationTitle("Progress")
        .onAppear {
            calculateOverallStats()
        }
        .onChange(of: habits.count) { oldValue, newValue in
            calculateOverallStats()
        }
    }

    private func overallStatsSection(_ stats: OverallStats) -> some View {
        VStack(spacing: 16) {
            Text("Overall Statistics")
                .font(.title2)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 12) {
                OverallStatCard(
                    title: "Active Habits",
                    value: "\(stats.activeHabitsCount)",
                    icon: "checkmark.circle.fill",
                    color: .blue
                )

                OverallStatCard(
                    title: "Completion Rate",
                    value: "\(Int(stats.overallCompletionRate * 100))%",
                    icon: "chart.bar.fill",
                    color: .green
                )
            }

            HStack(spacing: 12) {
                OverallStatCard(
                    title: "Longest Streak",
                    value: "\(stats.longestStreak)",
                    icon: "flame.fill",
                    color: .orange
                )

                OverallStatCard(
                    title: "Total Check-ins",
                    value: "\(stats.totalCompletions)",
                    icon: "checkmark.square.fill",
                    color: .purple
                )
            }
        }
    }

    private var habitsLeaderboardSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Habits by Streak")
                .font(.title3)
                .fontWeight(.semibold)

            ForEach(habitsSortedByStreak) { habit in
                HabitStreakRow(habit: habit)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }

    private var habitsSortedByStreak: [Habit] {
        habits.sorted { habit1, habit2 in
            AnalyticsService.calculateStreak(for: habit1) >
            AnalyticsService.calculateStreak(for: habit2)
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 80))
                .foregroundStyle(.secondary)

            Text("No Progress Yet")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Start tracking habits to see your progress here")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func calculateOverallStats() {
        overallStats = AnalyticsService.calculateOverallStats(habits: habits)
    }
}

struct OverallStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundStyle(color)

            Text(value)
                .font(.title)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct HabitStreakRow: View {
    let habit: Habit
    @State private var streak: Int = 0
    @State private var completionRate: Double = 0.0

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: habit.color) ?? .blue)
                    .frame(width: 40, height: 40)

                if let icon = habit.icon {
                    Image(systemName: icon)
                        .foregroundStyle(.white)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.headline)

                Text("\(Int(completionRate * 100))% complete")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                    Text("\(streak)")
                        .fontWeight(.semibold)
                }

                Text("day streak")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
        .onAppear {
            streak = AnalyticsService.calculateStreak(for: habit)
            completionRate = AnalyticsService.calculateCompletionRate(for: habit)
        }
    }
}

#Preview {
    NavigationStack {
        ProgressView()
            .modelContainer(ModelContainer.preview)
    }
}
