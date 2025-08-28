import Foundation
import SwiftUI
import RevenueCat

enum AppTheme: String, CaseIterable {
    case light = "light"
    case dark = "dark"
    case system = "system"
    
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

class AppState: ObservableObject {
    static var shared: AppState?
    
    @Published var selectedTab: Int = 0
    @Published var currentTheme: AppTheme = .system
    @Published var hasCompletedOnboarding: Bool = false
    @Published var showingOnboarding: Bool = false
    @Published var showingPaywall: Bool = false
    @Published var isSubscriber: Bool = false
    @Published var customerInfo: CustomerInfo?
    
    // Daily usage tracking
    @Published var dailyUsageCount: Int = 0
    @Published var lastUsageDate: Date = Date()
    
    // Usage limits
    static let dailyFreeLimit = 30
    
    private let hasCompletedOnboardingKey = "hasCompletedOnboarding"
    private let currentThemeKey = "currentTheme"
    private let dailyUsageCountKey = "dailyUsageCount"
    private let lastUsageDateKey = "lastUsageDate"
    
    init() {
        AppState.shared = self
        loadUserPreferences()
        checkOnboardingStatus()
        checkSubscriptionStatus()
    }
    
    // MARK: - Onboarding Management
    
    private func checkOnboardingStatus() {
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: hasCompletedOnboardingKey)
        // Show onboarding for new users, but don't show paywall yet
        showingOnboarding = !hasCompletedOnboarding
        showingPaywall = false // Never show paywall during initialization
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        showingOnboarding = false
        UserDefaults.standard.set(true, forKey: hasCompletedOnboardingKey)
        
        // After onboarding completes, show paywall if user is not a subscriber
        if !isSubscriber {
            showingPaywall = true
        }
    }
    
    func resetOnboarding() {
        hasCompletedOnboarding = false
        showingOnboarding = true
        showingPaywall = false
        UserDefaults.standard.set(false, forKey: hasCompletedOnboardingKey)
    }
    
    func dismissPaywallAndExitApp() {
        // Reset onboarding so user has to start over next time
        resetOnboarding()
        // Force exit the app
        exit(0)
    }
    
    func completeSubscription(customerInfo: CustomerInfo) {
        print("🎉 CompleteSubscription called!")
        print("🎉 Customer has \(customerInfo.entitlements.active.count) active entitlements")
        updateSubscriptionStatus(customerInfo: customerInfo)
        print("🎉 Setting showingPaywall = false, showingOnboarding = false")
        showingPaywall = false
        showingOnboarding = false
        print("🎉 User should now see the main app!")
    }
    
    
    // MARK: - Theme Management
    
    func setTheme(_ theme: AppTheme) {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentTheme = theme
        }
        UserDefaults.standard.set(theme.rawValue, forKey: currentThemeKey)
    }
    
    private func loadUserPreferences() {
        // Load theme preference
        if let themeString = UserDefaults.standard.string(forKey: currentThemeKey),
           let theme = AppTheme(rawValue: themeString) {
            currentTheme = theme
        }
        
        // Load usage tracking data
        loadUsageData()
        
        // Listen for app becoming active to check for new day
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.checkAndResetIfNewDay()
            self?.objectWillChange.send()
        }
    }
    
    private func loadUsageData() {
        dailyUsageCount = UserDefaults.standard.integer(forKey: dailyUsageCountKey)
        
        if let savedDate = UserDefaults.standard.object(forKey: lastUsageDateKey) as? Date {
            lastUsageDate = savedDate
            // The checkAndResetIfNewDay() function will handle the reset logic
        } else {
            // First time - set today as last usage date
            lastUsageDate = Date()
            saveUsageData()
        }
        
        // Always check if we need to reset for a new day after loading
        checkAndResetIfNewDay()
    }
    
    private func saveUsageData() {
        UserDefaults.standard.set(dailyUsageCount, forKey: dailyUsageCountKey)
        UserDefaults.standard.set(lastUsageDate, forKey: lastUsageDateKey)
        UserDefaults.standard.synchronize()
    }
    
    private func resetDailyUsage() {
        dailyUsageCount = 0
        lastUsageDate = Date()
        saveUsageData()
    }
    
    private func checkAndResetIfNewDay() {
        let currentDate = Date()
        
        // Check if we're in a new day compared to lastUsageDate
        if !Calendar.current.isDate(lastUsageDate, inSameDayAs: currentDate) {
            // It's a new day - reset the counter
            resetDailyUsage()
        }
    }
    
    // MARK: - Usage Tracking Public Methods
    
    func canUseVoiceToText() -> Bool {
        // Subscribers have unlimited usage
        if isSubscriber {
            return true
        }
        
        // Check if it's a new day
        if !Calendar.current.isDate(lastUsageDate, inSameDayAs: Date()) {
            resetDailyUsage()
        }
        
        return dailyUsageCount < AppState.dailyFreeLimit
    }
    
    func incrementUsage() {
        // Always check for new day before incrementing
        checkAndResetIfNewDay()
        
        dailyUsageCount += 1
        lastUsageDate = Date()
        saveUsageData()
        
        objectWillChange.send()
    }
    
    var remainingUsageToday: Int {
        // Subscribers have unlimited usage
        if isSubscriber {
            return 999
        }
        
        // Always check for new day before calculating remaining usage
        checkAndResetIfNewDay()
        
        return max(0, AppState.dailyFreeLimit - dailyUsageCount)
    }
    
    // MARK: - Public Usage Tracking Methods
    
    func refreshUsageCount() {
        // Force refresh usage data and check for new day
        loadUsageData()
        checkAndResetIfNewDay()
        objectWillChange.send()
    }
    
    func getCurrentUsageStatus() -> (used: Int, remaining: Int, canUse: Bool) {
        let remaining = remainingUsageToday
        return (
            used: dailyUsageCount,
            remaining: remaining,
            canUse: canUseVoiceToText()
        )
    }
    
    // MARK: - Debug/Testing Methods (Remove in production)
    
    func simulateNewDay() {
        // For testing: simulate a new day by setting lastUsageDate to yesterday
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
        lastUsageDate = yesterday
        saveUsageData()
        checkAndResetIfNewDay()
        objectWillChange.send()
    }
    
    func testIncrementUsage() {
        // For testing: increment usage and show current status
        incrementUsage()
        print("📊 Current usage status: \(dailyUsageCount)/\(AppState.dailyFreeLimit)")
        print("📊 Remaining today: \(remainingUsageToday)")
        print("📊 Can use: \(canUseVoiceToText())")
    }
    
    // MARK: - Subscription Management
    
    private func checkSubscriptionStatus() {
        Task {
            do {
                let customerInfo = try await Purchases.shared.customerInfo()
                await MainActor.run {
                    self.customerInfo = customerInfo
                    self.isSubscriber = !customerInfo.entitlements.active.isEmpty
                    
                    if self.isSubscriber {
                        // Subscribers: Skip onboarding and never show paywall
                        self.showingOnboarding = false
                        self.showingPaywall = false
                        // Mark onboarding as completed for subscribers so they don't see it next time
                        if !self.hasCompletedOnboarding {
                            self.hasCompletedOnboarding = true
                            UserDefaults.standard.set(true, forKey: self.hasCompletedOnboardingKey)
                        }
                    } else {
                        // Non-subscribers: Only show paywall if onboarding is completed AND not currently showing onboarding
                        // The onboarding flow itself will handle showing the paywall after completion
                        if self.hasCompletedOnboarding && !self.showingOnboarding {
                            self.showingPaywall = true
                        }
                        // If onboarding hasn't been completed, let the onboarding flow handle everything
                    }
                }
            } catch {
                print("Failed to get customer info: \(error)")
                await MainActor.run {
                    self.isSubscriber = false
                    // Only show paywall if onboarding is complete and not currently showing onboarding
                    // The onboarding flow itself will handle showing the paywall after completion
                    if self.hasCompletedOnboarding && !self.showingOnboarding {
                        self.showingPaywall = true
                    }
                }
            }
        }
    }
    
    func refreshSubscriptionStatus() {
        checkSubscriptionStatus()
    }
    
    func updateSubscriptionStatus(customerInfo: CustomerInfo) {
        self.customerInfo = customerInfo
        self.isSubscriber = !customerInfo.entitlements.active.isEmpty
    }
    
    // MARK: - Tab Management
    
    func selectTab(_ tabIndex: Int) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedTab = tabIndex
        }
    }
    
    // MARK: - App Statistics
    
    func getAppVersion() -> String {
        return Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
    
    func getBuildNumber() -> String {
        return Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
}

// MARK: - App Colors and Styling

extension AppState {
    var primaryColor: Color {
        switch currentTheme {
        case .light: return .blue
        case .dark: return Color(red: 0.4, green: 0.7, blue: 1.0)
        case .system: return .blue
        }
    }
    
    var secondaryColor: Color {
        switch currentTheme {
        case .light: return .purple
        case .dark: return Color(red: 0.8, green: 0.4, blue: 1.0)
        case .system: return .purple
        }
    }
    
    var backgroundGradient: LinearGradient {
        switch currentTheme {
        case .light, .system:
            // Use the same beautiful purple gradient as onboarding for light mode
            return LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.4, green: 0.2, blue: 0.8),  // Deep purple
                    Color.purple,
                    Color(red: 0.7, green: 0.4, blue: 1.0),  // Medium purple
                    Color(red: 0.9, green: 0.7, blue: 1.0)   // Light purple
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .dark:
            // Keep subtle gradient for dark mode
            return LinearGradient(
                gradient: Gradient(colors: [
                    primaryColor.opacity(0.1),
                    secondaryColor.opacity(0.1)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    var onboardingGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.4, green: 0.2, blue: 0.8),  // Deep purple
                Color.purple,
                Color(red: 0.7, green: 0.4, blue: 1.0),  // Medium purple
                Color(red: 0.9, green: 0.7, blue: 1.0)   // Light purple
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}