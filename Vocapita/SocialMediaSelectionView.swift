import SwiftUI

/// Pick where you're posting.
///
/// The platform the user chose during onboarding is pinned to the top under
/// "Your usual", so the common case is one tap instead of hunting a grid.
struct SocialMediaSelectionView: View {
    let transcribedText: String

    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedPlatform: SocialMediaPlatform?

    private let columns = [GridItem(.adaptive(minimum: 96), spacing: 12)]

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        if let usual = appState.primaryPlatform {
                            section("YOUR USUAL", platforms: [usual])
                        }

                        // Grouped so email and work chat are findable. The app
                        // is no longer social-only: the same "talk instead of
                        // type" motion saves more time on an email than on a
                        // caption.
                        ForEach(SocialMediaPlatform.Group.allCases, id: \.self) { group in
                            let platforms = SocialMediaPlatform.platforms(in: group)
                                .filter { $0 != appState.primaryPlatform }
                            if !platforms.isEmpty {
                                section(group.rawValue, platforms: platforms)
                            }
                        }
                    }
                    .padding(.horizontal, Metric.gutter)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
                }
            }
            .navigationTitle("What are we writing?")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                        .font(AppFont.label(15))
                        .foregroundStyle(AppColor.inkSoft)
                }
            }
            .sheet(item: $selectedPlatform) { platform in
                CaptionResultView(transcribedText: transcribedText, platform: platform)
                    .environmentObject(appState)
            }
        }
    }

    private func section(_ title: String, platforms: [SocialMediaPlatform]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(AppFont.caption(11))
                .foregroundStyle(AppColor.inkFaint)
                .tracking(0.9)

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(platforms) { platform in
                    PlatformTile(platform: platform) { select(platform) }
                }
            }
        }
    }

    private func select(_ platform: SocialMediaPlatform) {
        HapticManager.shared.buttonTap()

        // Subscribers and free users with credits left both go straight through.
        // v1.0 showed a hard paywall to every non-subscriber here, so no free
        // user could ever generate a single caption.
        guard appState.canGenerate() else {
            dismiss()
            appState.presentPaywall(trigger: .outOfCredits)
            return
        }
        selectedPlatform = platform
    }
}

private struct PlatformTile: View {
    let platform: SocialMediaPlatform
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 9) {
                SocialMediaIconView(platform: platform, size: 40)

                Text(platform.displayName)
                    .font(AppFont.label(13))
                    .foregroundStyle(AppColor.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColor.hairline, lineWidth: 1))
        }
        .buttonStyle(BouncyButtonStyle())
    }
}
