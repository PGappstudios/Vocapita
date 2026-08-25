import SwiftUI

/// Two tabs.
///
/// v1.0's three tabs were a "Home" marketing page, the recorder and settings.
/// The marketing page sat between the user and the only thing they opened the
/// app to do, so it's gone — recording is the home screen, and the third slot
/// now holds something worth returning for: every caption they've made.
struct MainTabView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            RecordingTabView()
                .tabItem {
                    Label("Create", systemImage: "mic.fill")
                }
                .tag(0)

            HistoryView()
                .tabItem {
                    Label("Saved", systemImage: "square.stack.fill")
                }
                .tag(1)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .tint(AppColor.coral)
        .onChange(of: appState.selectedTab) { _, _ in
            HapticManager.shared.navigation()
        }
    }
}
