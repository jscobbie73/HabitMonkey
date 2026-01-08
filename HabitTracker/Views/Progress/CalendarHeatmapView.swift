import SwiftUI

struct CalendarHeatmapView: View {
    let habit: Habit
    @State private var completionData: [CompletionData] = []

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Last 90 Days")
                .font(.headline)

            Text(habit.name)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(completionData) { data in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(colorForCompletion(data.completed))
                        .frame(height: 12)
                }
            }

            // Legend
            HStack(spacing: 8) {
                Text("Less")
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                ForEach(0..<5) { level in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(colorForLevel(level))
                        .frame(width: 12, height: 12)
                }

                Text("More")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .onAppear {
            completionData = AnalyticsService.getCompletionData(for: habit, lastDays: 90)
        }
    }

    private func colorForCompletion(_ completed: Bool) -> Color {
        completed ? Color.green : Color.gray.opacity(0.2)
    }

    private func colorForLevel(_ level: Int) -> Color {
        switch level {
        case 0: return Color.gray.opacity(0.2)
        case 1: return Color.green.opacity(0.3)
        case 2: return Color.green.opacity(0.5)
        case 3: return Color.green.opacity(0.7)
        case 4: return Color.green
        default: return Color.green
        }
    }
}

#Preview {
    let container = ModelContainer.preview
    let habit = Habit(name: "Morning Meditation", daysPerWeek: 7, goalLengthInDays: 30)
    container.mainContext.insert(habit)

    return CalendarHeatmapView(habit: habit)
        .modelContainer(container)
        .padding()
}
