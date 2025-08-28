import SwiftUI
import SwiftData
import RevenueCat

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    
    @State private var showingOnboardingResetAlert = false
    @State private var showingTermsAndPolicies = false
    
    var body: some View {
        NavigationStack {
            List {
                // Theme Section
                themeSection
                
                // App Preferences
                appPreferencesSection
                
                // About Section
                aboutSection
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 0) }
            .background(
                appState.backgroundGradient
                    .ignoresSafeArea()
            )
            .sheet(isPresented: $showingTermsAndPolicies) {
                TermsAndPoliciesView()
            }
            .alert("Reset Onboarding", isPresented: $showingOnboardingResetAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    appState.resetOnboarding()
                }
            } message: {
                Text("This will show the onboarding screens again when you restart the app.")
            }
        }
    }
    
    private var themeSection: some View {
        Section {
            VStack(spacing: 20) {
                // Section Header
                HStack {
                    Image(systemName: "paintbrush.fill")
                        .font(.title2)
                        .foregroundColor(appState.primaryColor)
                    
                    Text("Theme")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
                
                // Theme Options Grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 16) {
                    ForEach(AppTheme.allCases, id: \.self) { theme in
                        themeCardButton(for: theme)
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .listRowBackground(
            RoundedRectangle(cornerRadius: 12)
                .fill(.regularMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.linearGradient(
                            colors: [.white.opacity(0.3), .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                )
        )
        .listRowInsets(EdgeInsets(top: 16, leading: 20, bottom: 16, trailing: 20))
    }
    
    private var appPreferencesSection: some View {
        Section("App Preferences") {
            // Reset Onboarding
            Button(action: {
                HapticManager.shared.buttonTap()
                showingOnboardingResetAlert = true
            }) {
                HStack {
                    Image(systemName: "arrow.clockwise.circle.fill")
                        .foregroundColor(.orange)
                        .frame(width: 20)
                    
                    Text("Reset Onboarding")
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
            }
            .padding(.vertical, 4)
        }
        .listRowBackground(
            RoundedRectangle(cornerRadius: 12)
                .fill(.regularMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.linearGradient(
                            colors: [.white.opacity(0.3), .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                )
        )
    }
    
    
    private var aboutSection: some View {
        Section("About") {
            // App Version
            HStack {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(.blue)
                    .frame(width: 20)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Version")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    Text("1.0.0")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding(.vertical, 4)
            
            // Developer Info
            HStack {
                Image(systemName: "person.circle.fill")
                    .foregroundColor(.green)
                    .frame(width: 20)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Developer")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    Text("Pedro Gregorio")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .fontWeight(.semibold)
                }
                
                Spacer()
            }
            .padding(.vertical, 4)
            
            // Made with Love
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
                    .frame(width: 20)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Made with ❤️")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    Text("Built with passion")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding(.vertical, 4)
            
            // Privacy Policy
            Button(action: {
                if let url = URL(string: "https://vocapita.com/privacy") {
                    UIApplication.shared.open(url)
                }
            }) {
                HStack {
                    Image(systemName: "lock.shield.fill")
                        .foregroundColor(.purple)
                        .frame(width: 20)
                    
                    Text("Privacy Policy")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 4)
            
            // Terms of Service
            Button(action: {
                if let url = URL(string: "https://vocapita.com/terms") {
                    UIApplication.shared.open(url)
                }
            }) {
                HStack {
                    Image(systemName: "doc.text.fill")
                        .foregroundColor(.orange)
                        .frame(width: 20)
                    
                    Text("Terms of Service")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
        .listRowBackground(
            RoundedRectangle(cornerRadius: 12)
                .fill(.regularMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.linearGradient(
                            colors: [.white.opacity(0.3), .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                )
        )
    }
    
    // MARK: - Helper Functions
    
    private func themeCardButton(for theme: AppTheme) -> some View {
        let themeColor: Color = theme == .light ? .orange : theme == .dark ? .purple : appState.primaryColor
        
        return Button(action: {
            HapticManager.shared.selection()
            withAnimation(.bouncy(duration: 0.6)) {
                appState.setTheme(theme)
            }
        }) {
            VStack(spacing: 8) {
                // Theme Icon
                ZStack {
                    Circle()
                        .fill(themeColor.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: theme.iconName)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(themeColor)
                }
                
                // Theme Name
                Text(theme.displayName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(appState.currentTheme == theme ? themeColor.opacity(0.15) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(appState.currentTheme == theme ? themeColor : Color.clear, lineWidth: 2)
                    )
            )
            .scaleEffect(appState.currentTheme == theme ? 1.05 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TermsAndPoliciesView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 16) {
                        Image(systemName: "doc.text.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Text("Terms & Policies")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Please review our terms of service and privacy policy")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 20)
                    
                    // Sections
                    termsSection
                    privacySection
                    refundSection
                    contactSection
                }
                .padding(20)
            }
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 20) }
            .background(
                LinearGradient(
                    colors: [
                        Color.blue.opacity(0.1),
                        Color.purple.opacity(0.1),
                        Color.clear
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
            .overlay(alignment: .topTrailing) {
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
                .padding(.top, 60)
                .padding(.trailing, 20)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
            }
        }
    }
    
    private var termsSection: some View {
        PolicySection(
            title: "Terms of Service",
            icon: "doc.text.fill",
            iconColor: .blue,
            content: """
            By using Vocapita, you agree to these terms. The app provides voice-to-text transcription services with optional premium features.
            
            You are responsible for the content you transcribe and must comply with applicable laws. We reserve the right to modify these terms with notice.
            """
        )
    }
    
    private var privacySection: some View {
        PolicySection(
            title: "Privacy Policy",
            icon: "lock.shield.fill",
            iconColor: .green,
            content: """
            Your privacy is important to us. Voice recordings are processed locally when possible and securely transmitted for transcription.
            
            We collect minimal data necessary for app functionality and never share personal information with third parties without consent.
            """
        )
    }
    
    private var refundSection: some View {
        PolicySection(
            title: "Refund Policy",
            icon: "creditcard.fill",
            iconColor: .orange,
            content: """
            Subscriptions can be cancelled anytime through your App Store account settings. Refunds are handled according to Apple's standard refund policy.
            
            For questions about billing or refunds, contact Apple Support or reach out to us directly.
            """
        )
    }
    
    private var contactSection: some View {
        PolicySection(
            title: "Contact Us",
            icon: "envelope.fill",
            iconColor: .purple,
            content: """
            Questions about these terms or our app? We'd love to hear from you.
            
            Email: support@vocapita.com
            Website: vocapita.com
            """
        )
    }
    
    private func getCurrentDate() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: Date())
    }
}

struct PolicySection: View {
    let title: String
    let icon: String
    let iconColor: Color
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(iconColor)
                
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            Text(content)
                .font(.body)
                .foregroundColor(.secondary)
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
        }
        .padding(24)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.linearGradient(
                    colors: [.white.opacity(0.3), .clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
        )
    }
}