import SwiftUI
import CloudKit

struct SyncDebugView: View {
    @Environment(CloudSyncManager.self) private var syncManager
    @State private var containerStatus: String = "Checking..."
    @State private var accountStatus: String = "Checking..."
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("iCloud Sync Debug")
                .font(.headline)
                .padding(.bottom, 4)
            
            Group {
                HStack {
                    Text("iCloud Available:")
                    Spacer()
                    Text(syncManager.iCloudAvailable ? "✅ Yes" : "❌ No")
                        .foregroundStyle(syncManager.iCloudAvailable ? .green : .red)
                }
                
                HStack {
                    Text("Sync Status:")
                    Spacer()
                    syncStatusView
                }
                
                if let lastSync = syncManager.lastSyncDate {
                    HStack {
                        Text("Last Sync:")
                        Spacer()
                        Text(lastSync.formatted(date: .omitted, time: .standard))
                            .foregroundStyle(.secondary)
                    }
                }
                
                HStack {
                    Text("Account Status:")
                    Spacer()
                    Text(accountStatus)
                        .foregroundStyle(.secondary)
                }
                
                HStack {
                    Text("Container Status:")
                    Spacer()
                    Text(containerStatus)
                        .foregroundStyle(.secondary)
                }
            }
            .font(.subheadline)
            
            Button("Refresh Status") {
                Task {
                    await syncManager.checkiCloudStatus()
                    await checkDetailedStatus()
                }
            }
            .buttonStyle(.bordered)
            .padding(.top, 8)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .task {
            await checkDetailedStatus()
        }
    }
    
    @ViewBuilder
    private var syncStatusView: some View {
        switch syncManager.syncStatus {
        case .idle:
            Text("⚪ Idle")
        case .syncing:
            HStack(spacing: 4) {
                ProgressView()
                    .scaleEffect(0.8)
                Text("Syncing...")
            }
        case .success:
            Text("✅ Success")
                .foregroundStyle(.green)
        case .error(let message):
            Text("❌ Error")
                .foregroundStyle(.red)
        }
    }
    
    private func checkDetailedStatus() async {
        let container = CKContainer.default()
        
        // Check account status
        do {
            let status = try await container.accountStatus()
            await MainActor.run {
                switch status {
                case .available:
                    accountStatus = "✅ Available"
                case .noAccount:
                    accountStatus = "❌ No Account"
                case .restricted:
                    accountStatus = "⚠️ Restricted"
                case .couldNotDetermine:
                    accountStatus = "❓ Could Not Determine"
                case .temporarilyUnavailable:
                    accountStatus = "⏸️ Temporarily Unavailable"
                @unknown default:
                    accountStatus = "❓ Unknown"
                }
            }
        } catch {
            await MainActor.run {
                accountStatus = "❌ Error: \(error.localizedDescription)"
            }
        }
        
        // Check if container is accessible
        do {
            _ = try await container.privateCloudDatabase.fetchAllRecordZones()
            await MainActor.run {
                containerStatus = "✅ Accessible"
            }
        } catch {
            await MainActor.run {
                containerStatus = "❌ Error: \(error.localizedDescription)"
            }
        }
    }
}

#Preview {
    SyncDebugView()
        .environment(CloudSyncManager())
        .padding()
}
