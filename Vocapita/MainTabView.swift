import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        TabView(selection: $appState.selectedTab) {
            // Home Tab
            WelcomeView()
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }
                .tag(0)
            
            // Record Tab
            RecordingTabView()
                .tabItem {
                    Image(systemName: "mic")
                    Text("Record")
                }
                .tag(1)
            
            // Settings Tab
            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape")
                    Text("Settings")
                }
                .tag(2)
        }
        .tint(appState.primaryColor)
        .onChange(of: appState.selectedTab) { _, newValue in
            // Add subtle haptic feedback for tab changes
            HapticManager.shared.navigation()
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(AppState())
}