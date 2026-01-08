import SwiftUI
import Charts

struct CompletionChartView: View {
    let habit: Habit
    @State private var weeklyData: [CompletionData] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(habit.name)
                .font(.headline)

            Chart(weeklyData) { data in
                BarMark(
                    x: .value("Day", data.date, unit: .day),
                    y: .value("Completed", data.completed ? 1 : 0)
                )
                .foregroundStyle(data.completed ? Color.green : Color.gray.opacity(0.3))
                .cornerRadius(4)
            }
            .frame(height: 150)
            .chartYAxis {
                AxisMarks(values: [0, 1]) { value in
                    AxisValueLabel {
                        if let intValue = value.as(Int.self) {
                            Text(intValue == 1 ? "✓" : "✗")
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { value in
                    AxisValueLabel(format: .dateTime.weekday(.narrow))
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

#Preview {
    let container = ModelContainer.preview
    let habit = Habit(name: "Morning Meditation", daysPerWeek: 7, goalLengthInDays: 30)
    container.mainContext.insert(habit)

    return CompletionChartView(habit: habit)
        .modelContainer(container)
        .padding()
}
