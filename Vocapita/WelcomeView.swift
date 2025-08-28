import SwiftUI
import SwiftData

struct WelcomeView: View {
    @EnvironmentObject var appState: AppState
    
    @State private var currentTime = Date()
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Clean Header Section
                    headerSection
                    
                    // Feature Cards
                    featuresSection
                    
                    // Quick Action
                    actionSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 20) }
            }
            .background(
                appState.backgroundGradient
                    .ignoresSafeArea()
            )
            .navigationBarHidden(true)
            .onReceive(timer) { _ in
                currentTime = Date()
            }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 20) {
            // Vocapita logo
            Image("VocapitaLogo")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(appState.primaryColor.opacity(0.1))
                        .frame(width: 110, height: 110)
                )
                .shadow(color: appState.primaryColor.opacity(0.2), radius: 8, x: 0, y: 4)
            
            // Clean greeting - centered
            VStack(spacing: 8) {
                Text("Welcome to Voice to Caption")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                Text("Turn your voice into amazing content")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
    
    private var featuresSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Features")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primary)
                Spacer()
            }
            
            VStack(spacing: 12) {
                SimpleFeatureRow(
                    icon: "mic.fill",
                    title: "Voice to Text",
                    subtitle: "Record in any language",
                    color: .blue
                )
                
                SimpleFeatureRow(
                    icon: "sparkles",
                    title: "AI Captions",
                    subtitle: "Generate social media content",
                    color: .purple
                )
                
                SimpleFeatureRow(
                    icon: "square.and.arrow.up",
                    title: "Easy Sharing",
                    subtitle: "Export to all platforms",
                    color: .green
                )
            }
        }
    }
    
    private var actionSection: some View {
        VStack(spacing: 16) {
            // Main Action Button
            Button(action: {
                HapticManager.shared.buttonTap()
                appState.selectTab(1)
            }) {
                HStack(spacing: 16) {
                    Image(systemName: "mic.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.white)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Start Recording")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text("Tap to begin")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(20)
                .background(
                    LinearGradient(
                        colors: [appState.primaryColor, appState.secondaryColor],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: appState.primaryColor.opacity(0.3), radius: 12, x: 0, y: 6)
            }
            .buttonStyle(.plain)
        }
    }
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: currentTime)
        switch hour {
        case 0..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        default: return "Good Evening"
        }
    }
    
}

// MARK: - Clean Supporting Views

struct SimpleFeatureRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            // Clean icon
            Image(systemName: icon)
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.1))
                .clipShape(Circle())
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(.linearGradient(
                    colors: [.white.opacity(0.3), .clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
        )
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}


#Preview {
    WelcomeView()
        .environmentObject(AppState())
}