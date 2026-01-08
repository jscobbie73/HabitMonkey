import SwiftUI
import SwiftData

@main
struct HabitTrackerApp: App {
    @StateObject private var notificationManager = NotificationManager()
    @StateObject private var cloudSyncManager = CloudSyncManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(notificationManager)
                .environmentObject(cloudSyncManager)
        }
        .modelContainer(ModelContainer.shared)
    }
}
