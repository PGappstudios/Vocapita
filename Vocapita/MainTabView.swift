import SwiftUI

/// Two tabs.
///
/// v1.0 had three: a "Home" tab that was really an in-app marketing page, the
/// recorder, and settings. The marketing page sat between the user and the one
/// thing they opened the app to do, so it's gone — recording is the home screen.
struct MainTabView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            RecordingTabView()
                .tabItem {
                    Label("Create", systemImage: "mic.fill")
                }
                .tag(0)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(1)
        }
        .tint(AppColor.coral)
        .onChange(of: appState.selectedTab) { _, _ in
            HapticManager.shared.navigation()
        }
    }
}
