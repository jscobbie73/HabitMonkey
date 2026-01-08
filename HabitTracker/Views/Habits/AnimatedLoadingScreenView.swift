import SwiftUI

struct AnimatedLoadingScreenView: View {
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0.5
    
    var body: some View {
        ZStack {
            // Background with gradient
            LinearGradient(
                colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Your logo with pulse animation
                Image("LaunchLogo") // Replace with your image name
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150, height: 150)
                    .scaleEffect(scale)
                    .opacity(opacity)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                            scale = 1.1
                            opacity = 1.0
                        }
                    }
                
                // Loading indicator
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.blue)
                
                // App name or tagline
                Text("Habit Tracker")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
            }
        }
    }
}

#Preview {
    AnimatedLoadingScreenView()
}
