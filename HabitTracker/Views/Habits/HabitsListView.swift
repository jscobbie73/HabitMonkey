import SwiftUI
import SwiftData

struct HabitsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Query(sort: \Habit.createdAt, order: .reverse) private var habits: [Habit]

    @State private var showingAddHabit = false
    @State private var searchText = ""

    private var columns: [GridItem] {
        if horizontalSizeClass == .regular {
            // iPad: 2-3 adaptive columns
            return [GridItem(.adaptive(minimum: 300, maximum: 400), spacing: 16)]
        } else {
            // iPhone: 1 column
            return [GridItem(.flexible())]
        }
    }

    private var filteredHabits: [Habit] {
        if searchText.isEmpty {
            return habits
        } else {
            return habits.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }

    var body: some View {
        ZStack {
            if filteredHabits.isEmpty {
                emptyStateView
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(filteredHabits) { habit in
                            NavigationLink(destination: HabitDetailView(habit: habit)) {
                                HabitRowView(habit: habit)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
                .searchable(text: $searchText, prompt: "Search habits")
            }
        }
        .navigationTitle("My Habits")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddHabit = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
            }
        }
        .sheet(isPresented: $showingAddHabit) {
            NavigationStack {
                AddEditHabitView()
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "checklist")
                .font(.system(size: 80))
                .foregroundStyle(.secondary)

            Text("No Habits Yet")
                .font(.title2)
                .fontWeight(.semibold)

            Text(searchText.isEmpty
                ? "Start building better habits by tapping the + button"
                : "No habits match '\(searchText)'")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if searchText.isEmpty {
                Button {
                    showingAddHabit = true
                } label: {
                    Label("Add Habit", systemImage: "plus.circle.fill")
                        .font(.headline)
                        .padding()
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .cornerRadius(12)
                }
            }
        }
        .padding()
    }
}

#Preview {
    NavigationStack {
        HabitsListView()
            .modelContainer(ModelContainer.preview)
    }
}
