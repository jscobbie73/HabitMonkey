import SwiftUI
import SwiftData

struct HabitRowView: View {
    let habit: Habit
    @State private var streak: Int = 0

    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color(hex: habit.color) ?? .blue)
                    .frame(width: 50, height: 50)

                if let icon = habit.icon {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundStyle(.white)
                } else {
                    Image(systemName: "star.fill")
                        .font(.title3)
                        .foregroundStyle(.white)
                }
            }

            // Habit Info
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.headline)

                HStack(spacing: 8) {
                    Label("\(habit.daysPerWeek)x/week", systemImage: "calendar")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Label("\(habit.goalLengthInDays) days", systemImage: "target")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if streak > 0 {
                    Label("\(streak) day streak", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }

            Spacer()

            // Check-in Button
            CheckInButtonView(habit: habit)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .onAppear {
            streak = AnalyticsService.calculateStreak(for: habit)
        }
    }
}

// Color extension to parse hex strings
extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0

        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }

        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0

        self.init(red: r, green: g, blue: b)
    }
}

#Preview {
    let container = ModelContainer.preview
    let habit = Habit(name: "Morning Meditation", daysPerWeek: 7, goalLengthInDays: 30)
    container.mainContext.insert(habit)

    return HabitRowView(habit: habit)
        .modelContainer(container)
        .padding()
}
