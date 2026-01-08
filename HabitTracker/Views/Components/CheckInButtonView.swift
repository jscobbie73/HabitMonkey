import SwiftUI
import SwiftData

struct CheckInButtonView: View {
    let habit: Habit
    @Environment(\.modelContext) private var modelContext
    @State private var isCompleted: Bool = false
    @State private var showCheckmark: Bool = false

    var body: some View {
        Button(action: toggleCompletion) {
            ZStack {
                Circle()
                    .stroke(isCompleted ? Color.green : Color.gray.opacity(0.3), lineWidth: 3)
                    .frame(width: 44, height: 44)

                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.green)
                        .scaleEffect(showCheckmark ? 1.0 : 0.5)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: showCheckmark)
                }
            }
        }
        .buttonStyle(.plain)
        .onAppear {
            checkTodayCompletion()
        }
    }

    private func toggleCompletion() {
        if isCompleted {
            removeTodayCompletion()
        } else {
            addCompletion()
        }
    }

    private func addCompletion() {
        let record = CompletionRecord(habit: habit)
        modelContext.insert(record)

        withAnimation {
            isCompleted = true
            showCheckmark = true
        }

        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    private func removeTodayCompletion() {
        let today = Calendar.current.startOfDay(for: Date())
        if let completion = habit.completions.first(where: {
            Calendar.current.isDate($0.completedAt, inSameDayAs: today)
        }) {
            modelContext.delete(completion)

            withAnimation {
                isCompleted = false
                showCheckmark = false
            }
        }
    }

    private func checkTodayCompletion() {
        let today = Calendar.current.startOfDay(for: Date())
        isCompleted = habit.completions.contains {
            Calendar.current.isDate($0.completedAt, inSameDayAs: today)
        }
        showCheckmark = isCompleted
    }
}

#Preview {
    let container = ModelContainer.preview
    let habit = Habit(name: "Morning Meditation", daysPerWeek: 7, goalLengthInDays: 30)
    container.mainContext.insert(habit)

    return CheckInButtonView(habit: habit)
        .modelContainer(container)
        .padding()
}
