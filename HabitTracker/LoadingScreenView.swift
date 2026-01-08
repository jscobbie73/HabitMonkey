import SwiftUI

struct LoadingScreenView: View {
    @State private var isRotating = false
    
    var body: some View {
        ZStack {
            // Background
            Color(.systemBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Your logo image - change "launchscreen" to match your asset name
                Image("launchscreen")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
                
                // Optional: Loading indicator
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.blue)
                
                // Optional: Loading text
                Text("Loading...")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    LoadingScreenView()
}
