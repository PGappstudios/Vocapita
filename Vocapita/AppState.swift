import Foundation
import SwiftUI
import StoreKit
import RevenueCat

enum AppTheme: String, CaseIterable {
    case light, dark, system

    var displayName: String {
        switch self {
        case .light: return "Light"
        case .dark: return "Dark"
        case .system: return "System"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }

    var iconName: String {
        switch self {
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        case .system: return "gear"
        }
    }
}

/// Why the paywall is being shown. Drives the headline copy on the paywall.
enum PaywallTrigger {
    case outOfCredits      // used all free generations — the main conversion moment
    case userTapped        // tapped "Go Pro" from Settings or the credit pill
    case afterOnboarding   // soft intro offer, always dismissible
}

@MainActor
final class AppState: ObservableObject {
    static var shared: AppState?

    @Published var selectedTab: Int = 0
    @Published var currentTheme: AppTheme = .system
    @Published var hasCompletedOnboarding: Bool = false
    @Published var showingOnboarding: Bool = false
    @Published var showingPaywall: Bool = false
    @Published var paywallTrigger: PaywallTrigger = .outOfCredits
    @Published var isSubscriber: Bool = false
    /// True once the first entitlement check has answered (or failed), so the
    /// root never flashes the paywall at a returning subscriber.
    @Published var subscriptionChecked: Bool = false
    @Published var customerInfo: CustomerInfo?

    /// Free generations used, lifetime. NOT per-day.
    ///
    /// v1.0 had a 30/day limit behind a hard paywall, so it was unreachable —
    /// nobody ever saw the app work. A small lifetime allowance means every new
    /// user reaches the "it wrote my caption" moment before being asked to pay.
    @Published var freeGenerationsUsed: Int = 0

    static let freeGenerationLimit = 5

    /// What the user told us during onboarding. Feeds the caption prompt so the
    /// output sounds like their niche instead of generic marketing filler.
    @Published var userTopics: [String] = []
    @Published var primaryPlatform: SocialMediaPlatform?
    @Published var userName: String = ""

    /// The hours-per-year figure the user arrived at during onboarding, kept so
    /// the paywall can close with *their* number instead of a generic pitch.
    @Published var estimatedHoursPerYear: Int = 0

    /// The language finished posts are written in — independent of what the
    /// user speaks, so a Portuguese speaker can post to an English audience.
    @Published var outputLanguage: OutputLanguage = .auto

    private let hasCompletedOnboardingKey = "hasCompletedOnboarding"
    private let currentThemeKey = "currentTheme"
    private let freeGenerationsUsedKey = "freeGenerationsUsed"
    private let successfulGenerationsKey = "successfulGenerations"
    private let hasRequestedReviewKey = "hasRequestedReview"
    private let userTopicsKey = "userTopics"
    private let primaryPlatformKey = "primaryPlatform"
    private let userNameKey = "userName"
    private let estimatedHoursKey = "estimatedHoursPerYear"
    private let outputLanguageKey = "outputLanguage"

    init() {
        ReviewGate.markFirstOpen()
        loadUserPreferences()
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: hasCompletedOnboardingKey)
        showingOnboarding = !hasCompletedOnboarding
        AppState.shared = self
        checkSubscriptionStatus()
    }

    // MARK: - Onboarding

    func completeOnboarding() {
        hasCompletedOnboarding = true
        showingOnboarding = false
        UserDefaults.standard.set(true, forKey: hasCompletedOnboardingKey)

        // No free use: the root view shows the hard paywall to anyone without
        // a subscription once onboarding is done (VocapitaApp).
    }

    func resetOnboarding() {
        hasCompletedOnboarding = false
        showingOnboarding = true
        showingPaywall = false
        UserDefaults.standard.set(false, forKey: hasCompletedOnboardingKey)
    }

    func saveName(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        userName = trimmed
        UserDefaults.standard.set(trimmed, forKey: userNameKey)
    }

    func setOutputLanguage(_ language: OutputLanguage) {
        outputLanguage = language
        UserDefaults.standard.set(language.rawValue, forKey: outputLanguageKey)
    }

    func saveTimeEstimate(hoursPerYear: Int) {
        estimatedHoursPerYear = hoursPerYear
        UserDefaults.standard.set(hoursPerYear, forKey: estimatedHoursKey)
    }

    /// Hours we can credibly claim back. Conservative on purpose: the user still
    /// has to speak and read the result, so we never promise the whole figure.
    var estimatedHoursSaved: Int {
        max(1, Int(Double(estimatedHoursPerYear) * 0.85))
    }

    func saveProfile(topics: [String], primaryPlatform: SocialMediaPlatform?) {
        userTopics = topics
        self.primaryPlatform = primaryPlatform
        UserDefaults.standard.set(topics, forKey: userTopicsKey)
        UserDefaults.standard.set(primaryPlatform?.rawValue, forKey: primaryPlatformKey)
    }

    // MARK: - Paywall

    func presentPaywall(trigger: PaywallTrigger) {
        paywallTrigger = trigger
        showingPaywall = true
    }

    /// Closes the paywall and returns the user to the app.
    ///
    /// v1.0 called `exit(0)` here, which force-quit the app for anyone who did
    /// not subscribe. That is an App Store 2.1 rejection risk and it meant
    /// effectively no user ever reached the main screen. Never do this.
    func dismissPaywall() {
        showingPaywall = false
    }

    func completeSubscription(customerInfo: CustomerInfo) {
        updateSubscriptionStatus(customerInfo: customerInfo)
        showingPaywall = false
        showingOnboarding = false
    }

    // MARK: - Theme

    func setTheme(_ theme: AppTheme) {
        withAnimation(.easeInOut(duration: 0.3)) { currentTheme = theme }
        UserDefaults.standard.set(theme.rawValue, forKey: currentThemeKey)
    }

    private func loadUserPreferences() {
        if let raw = UserDefaults.standard.string(forKey: currentThemeKey),
           let theme = AppTheme(rawValue: raw) {
            currentTheme = theme
        }
        freeGenerationsUsed = UserDefaults.standard.integer(forKey: freeGenerationsUsedKey)
        userTopics = UserDefaults.standard.stringArray(forKey: userTopicsKey) ?? []
        userName = UserDefaults.standard.string(forKey: userNameKey) ?? ""
        estimatedHoursPerYear = UserDefaults.standard.integer(forKey: estimatedHoursKey)
        if let raw = UserDefaults.standard.string(forKey: outputLanguageKey),
           let saved = OutputLanguage(rawValue: raw) {
            outputLanguage = saved
        } else {
            // First launch: guess from the phone's own language rather than
            // making the user choose before they've seen anything.
            outputLanguage = .deviceDefault
        }
        if let raw = UserDefaults.standard.string(forKey: primaryPlatformKey) {
            primaryPlatform = SocialMediaPlatform(rawValue: raw)
        }
    }

    // MARK: - Usage

    var remainingFreeGenerations: Int {
        max(0, AppState.freeGenerationLimit - freeGenerationsUsed)
    }

    func canGenerate() -> Bool {
        isSubscriber
    }

    /// Call after a generation actually succeeds — never on failure, so a
    /// network error doesn't silently burn one of the free tries.
    func consumeFreeGeneration() {
        guard !isSubscriber else { return }
        freeGenerationsUsed += 1
        UserDefaults.standard.set(freeGenerationsUsed, forKey: freeGenerationsUsedKey)
    }

    // MARK: - Ratings

    /// Studio rule (Guide Apps Master/Reviews/ask-for-review.md): only 10+ days
    /// after the first open, right after a success, never in onboarding, once
    /// per version and 90+ days apart.
    func requestReviewNow() {
        guard ReviewGate.canAsk else { return }
        ReviewGate.didAsk()

        Task {
            try? await Task.sleep(for: .seconds(0.8))
            if let scene = UIApplication.shared.connectedScenes
                .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
                AppStore.requestReview(in: scene)
            }
        }
    }

    /// A caption was just made: the happy moment the review rule asks for.
    func recordSuccessfulGeneration() {
        let count = UserDefaults.standard.integer(forKey: successfulGenerationsKey) + 1
        UserDefaults.standard.set(count, forKey: successfulGenerationsKey)
        requestReviewNow()
    }

    // MARK: - Subscription

    private func checkSubscriptionStatus() {
        Task {
            let info = try? await Purchases.shared.customerInfo()
            defer { self.subscriptionChecked = true }
            guard let info else { return }
            self.customerInfo = info
            self.isSubscriber = !info.entitlements.active.isEmpty

            // Subscribers skip onboarding entirely.
            if self.isSubscriber {
                self.showingOnboarding = false
                self.showingPaywall = false
                if !self.hasCompletedOnboarding {
                    self.hasCompletedOnboarding = true
                    UserDefaults.standard.set(true, forKey: self.hasCompletedOnboardingKey)
                }
            }
            // Non-subscribers meet the hard paywall at the root (VocapitaApp).
        }
    }

    func refreshSubscriptionStatus() { checkSubscriptionStatus() }

    func updateSubscriptionStatus(customerInfo: CustomerInfo) {
        self.customerInfo = customerInfo
        self.isSubscriber = !customerInfo.entitlements.active.isEmpty
    }

    // MARK: - Misc

    func selectTab(_ index: Int) {
        withAnimation(.easeInOut(duration: 0.2)) { selectedTab = index }
    }

    func getAppVersion() -> String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    func getBuildNumber() -> String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
}

// MARK: - Colors

extension AppState {
    var primaryColor: Color {
        currentTheme == .dark ? Color(red: 0.4, green: 0.7, blue: 1.0) : .blue
    }

    var secondaryColor: Color {
        currentTheme == .dark ? Color(red: 0.8, green: 0.4, blue: 1.0) : .purple
    }

    var backgroundGradient: LinearGradient {
        switch currentTheme {
        case .light, .system:
            return LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.4, green: 0.2, blue: 0.8),
                    Color.purple,
                    Color(red: 0.7, green: 0.4, blue: 1.0),
                    Color(red: 0.9, green: 0.7, blue: 1.0)
                ]),
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case .dark:
            return LinearGradient(
                gradient: Gradient(colors: [primaryColor.opacity(0.1), secondaryColor.opacity(0.1)]),
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        }
    }

    var onboardingGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.4, green: 0.2, blue: 0.8),
                Color.purple,
                Color(red: 0.7, green: 0.4, blue: 1.0),
                Color(red: 0.9, green: 0.7, blue: 1.0)
            ]),
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }
}


/// Review timing per Guide Apps Master/Reviews/ask-for-review.md.
enum ReviewGate {
    private static let d = UserDefaults.standard
    private static let firstOpenKey = "review.firstOpen"
    private static let lastAskKey = "review.lastAsk"
    private static let lastVersionKey = "review.lastVersion"

    static func markFirstOpen() {
        if d.object(forKey: firstOpenKey) == nil { d.set(Date(), forKey: firstOpenKey) }
    }

    static var canAsk: Bool {
        guard let first = d.object(forKey: firstOpenKey) as? Date else { return false }
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        let days = Calendar.current.dateComponents([.day], from: first, to: .now).day ?? 0
        if days < 10 { return false }
        if d.string(forKey: lastVersionKey) == version { return false }
        if let last = d.object(forKey: lastAskKey) as? Date,
           Date().timeIntervalSince(last) < 90 * 86_400 { return false }
        return true
    }

    static func didAsk() {
        d.set(Date(), forKey: lastAskKey)
        d.set(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String, forKey: lastVersionKey)
    }
}
