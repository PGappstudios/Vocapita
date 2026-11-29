import SwiftUI
import RevenueCat

/// Settings, rebuilt on the design system.
///
/// v1.0 used a stock grouped List sitting on the purple gradient, plus a
/// "Made with ❤️ / Built with passion" card that told the user nothing. This is
/// the same handful of real controls, on the app's own surfaces.
struct SettingsView: View {
    @EnvironmentObject var appState: AppState

    @State private var showingTermsAndPolicies = false
    @State private var showingLanguagePicker = false
    @State private var showingResetAlert = false
    @State private var isRestoring = false
    @State private var restoreMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        if !appState.isSubscriber { upgradeCard }
                        else { subscriberCard }

                        themeCard
                        preferencesCard
                        aboutCard
                        studioCard
                    }
                    .padding(.horizontal, Metric.gutter)
                    .padding(.top, 4)
                    .padding(.bottom, 28)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingTermsAndPolicies) { TermsAndPoliciesView() }
            .sheet(isPresented: $showingLanguagePicker) {
                LanguagePickerView(selected: appState.outputLanguage) {
                    appState.setOutputLanguage($0)
                }
            }
            .alert("Start over?", isPresented: $showingResetAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Start over", role: .destructive) { appState.resetOnboarding() }
            } message: {
                Text("You'll see the intro again next time you open the app. Your saved captions stay put.")
            }
        }
    }

    // MARK: - Subscription

    private var upgradeCard: some View {
        Button {
            HapticManager.shared.buttonTap()
            appState.presentPaywall(trigger: .userTapped)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.22), in: RoundedRectangle(cornerRadius: 13))

                VStack(alignment: .leading, spacing: 3) {
                    Text("Go unlimited")
                        .font(AppFont.headline(17))
                        .foregroundStyle(.white)
                    Text("\(appState.remainingFreeGenerations) free left · Free trial available")
                        .font(AppFont.body(13))
                        .foregroundStyle(.white.opacity(0.85))
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding(18)
            .background(AppColor.heroGradient, in: RoundedRectangle(cornerRadius: Metric.cardRadius))
            .shadow(color: AppColor.coral.opacity(0.3), radius: 14, y: 6)
        }
        .buttonStyle(BouncyButtonStyle())
    }

    private var subscriberCard: some View {
        Card {
            HStack(spacing: 14) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(AppColor.mint)

                VStack(alignment: .leading, spacing: 2) {
                    Text("You're all set")
                        .font(AppFont.headline(16))
                        .foregroundStyle(AppColor.ink)
                    Text("Unlimited captions, messages and emails.")
                        .font(AppFont.body(13))
                        .foregroundStyle(AppColor.inkSoft)
                }

                Spacer(minLength: 0)
            }
        }
    }

    // MARK: - Theme

    private var themeCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                cardTitle("Appearance", icon: "paintbrush.fill")

                HStack(spacing: 9) {
                    ForEach(AppTheme.allCases, id: \.self) { theme in
                        themeOption(theme)
                    }
                }
            }
        }
    }

    private func themeOption(_ theme: AppTheme) -> some View {
        let isSelected = appState.currentTheme == theme
        return Button {
            appState.setTheme(theme)
            HapticManager.shared.lightImpact()
        } label: {
            VStack(spacing: 7) {
                Image(systemName: theme.iconName)
                    .font(.system(size: 17))
                Text(theme.displayName)
                    .font(AppFont.label(13))
            }
            .foregroundStyle(isSelected ? .white : AppColor.inkSoft)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 14).fill(AppColor.heroGradient)
                } else {
                    RoundedRectangle(cornerRadius: 14).fill(AppColor.surfaceAlt)
                }
            }
        }
        .buttonStyle(BouncyButtonStyle())
    }

    // MARK: - Preferences

    private var preferencesCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 4) {
                cardTitle("General", icon: "slider.horizontal.3")
                    .padding(.bottom, 8)

                row(icon: "globe", title: "Post language",
                    detail: appState.outputLanguage == .auto
                        ? "Same language you speak"
                        : appState.outputLanguage.nativeName) {
                    showingLanguagePicker = true
                }

                divider

                row(icon: "arrow.counterclockwise", title: "Restore purchases",
                    detail: restoreMessage, isLoading: isRestoring) {
                    Task { await restore() }
                }

                divider

                row(icon: "sparkles", title: "Watch the intro again", detail: nil) {
                    showingResetAlert = true
                }
            }
        }
    }

    // MARK: - About

    private var aboutCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 4) {
                cardTitle("About", icon: "info.circle.fill")
                    .padding(.bottom, 8)

                row(icon: "doc.text", title: "Terms & privacy", detail: nil) {
                    showingTermsAndPolicies = true
                }

                divider

                HStack {
                    Text("Version")
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.ink)
                    Spacer()
                    Text("\(appState.getAppVersion()) (\(appState.getBuildNumber()))")
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.inkFaint)
                        .monospacedDigit()
                }
                .padding(.vertical, 13)

            }
        }
    }

    // MARK: - Studio

    /// Sits at the very end, where someone who has read this far is someone who
    /// likes the app. That is the only worthwhile moment to mention the others.
    private var studioCard: some View {
        Link(destination: AppLinks.studio) {
            VStack(spacing: 12) {
                BrandMark(size: 48)

                VStack(spacing: 4) {
                    Text("PG App Studios")
                        .font(AppFont.headline(17))
                        .foregroundStyle(AppColor.ink)

                    Text("A small studio in Portugal making apps for everyday life.")
                        .font(AppFont.body(14))
                        .foregroundStyle(AppColor.inkSoft)
                        .multilineTextAlignment(.center)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                HStack(spacing: 6) {
                    Text("See our other apps")
                        .font(AppFont.label(15))
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 11)
                .background(AppColor.heroGradient, in: Capsule())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .padding(.horizontal, 20)
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Metric.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: Metric.cardRadius)
                .stroke(AppColor.hairline, lineWidth: 1))
        }
        .buttonStyle(BouncyButtonStyle())
    }

    // MARK: - Pieces

    private func cardTitle(_ text: String, icon: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppColor.coral)
            Text(text)
                .font(AppFont.headline(15))
                .foregroundStyle(AppColor.ink)
        }
    }

    private var divider: some View {
        Rectangle().fill(AppColor.hairline).frame(height: 1)
    }

    private func row(icon: String, title: String, detail: String?,
                     isLoading: Bool = false, action: @escaping () -> Void) -> some View {
        Button {
            HapticManager.shared.lightImpact()
            action()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundStyle(AppColor.inkSoft)
                    .frame(width: 22)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.ink)
                    if let detail {
                        Text(detail)
                            .font(AppFont.caption(12))
                            .foregroundStyle(AppColor.inkFaint)
                    }
                }

                Spacer(minLength: 0)

                if isLoading {
                    ProgressView().tint(AppColor.inkFaint)
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AppColor.inkFaint)
                }
            }
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func restore() async {
        isRestoring = true
        restoreMessage = nil
        do {
            let info = try await Purchases.shared.restorePurchases()
            appState.updateSubscriptionStatus(customerInfo: info)
            restoreMessage = info.entitlements.active.isEmpty
                ? "No previous purchase found on this Apple ID"
                : nil
            if !info.entitlements.active.isEmpty { HapticManager.shared.success() }
        } catch {
            restoreMessage = "Couldn't restore. Please try again."
        }
        isRestoring = false
    }
}

/// Links out to the real documents rather than restating them.
///
/// v1.0 carried four sections of policy prose written into the app. The moment
/// the hosted policy is edited, that copy is wrong — and the App Store listing
/// points at the hosted one, so the two would disagree in public.
struct TermsAndPoliciesView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        plainEnglish

                        Card {
                            VStack(spacing: 0) {
                                linkRow("doc.text", "Terms of Use", AppLinks.terms)
                                Rectangle().fill(AppColor.hairline).frame(height: 1)
                                linkRow("hand.raised", "Privacy Policy", AppLinks.privacy)
                                Rectangle().fill(AppColor.hairline).frame(height: 1)
                                linkRow("creditcard", "Manage subscription", AppLinks.manageSubscription)
                                Rectangle().fill(AppColor.hairline).frame(height: 1)
                                linkRow("envelope", "Contact us", AppLinks.support)
                            }
                        }
                    }
                    .padding(.horizontal, Metric.gutter)
                    .padding(.top, 6)
                    .padding(.bottom, 28)
                }
            }
            .navigationTitle("Terms & privacy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(AppFont.headline(15))
                        .foregroundStyle(AppColor.coral)
                }
            }
        }
    }

    /// A plain summary of what actually happens to a recording. Not a
    /// substitute for the policy — just the part people actually wonder about.
    private var plainEnglish: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text("In plain English")
                    .font(AppFont.headline(16))
                    .foregroundStyle(AppColor.ink)

                bullet("Your recording goes through our server to OpenAI, an outside AI service, which turns it into text. We don't keep the audio.")
                bullet("That text and your choices, like tone and topics, go to OpenAI the same way to write and translate your results.")
                bullet("Your saved captions stay on this phone, not on our server. Deleting the app deletes them.")
                bullet("A random ID for this install limits requests, and RevenueCat handles your subscription.")
                bullet("We don't need an account, and we don't sell your data.")
            }
        }
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 9) {
            Circle()
                .fill(AppColor.coral)
                .frame(width: 5, height: 5)
                .padding(.top, 7)

            Text(text)
                .font(AppFont.body(14))
                .foregroundStyle(AppColor.inkSoft)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func linkRow(_ icon: String, _ title: String, _ url: URL) -> some View {
        Link(destination: url) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundStyle(AppColor.inkSoft)
                    .frame(width: 22)

                Text(title)
                    .font(AppFont.body(15))
                    .foregroundStyle(AppColor.ink)

                Spacer(minLength: 0)

                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppColor.inkFaint)
            }
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
    }
}
