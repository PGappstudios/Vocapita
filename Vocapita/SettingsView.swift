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
                    Text("\(appState.remainingFreeGenerations) free left · 3 days free to try")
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

                divider

                HStack {
                    Text("Made by")
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.ink)
                    Spacer()
                    Text("PG App Studios")
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.inkFaint)
                }
                .padding(.vertical, 13)
            }
        }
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