//
//  VocapitaApp.swift
//  Vocapita
//
//  Created by Pedro Gregorio on 23/07/2025.
//

import SwiftUI
import SwiftData
import RevenueCat

@main
struct VocapitaApp: App {
    @StateObject private var appState = AppState()

    init() {
        Purchases.logLevel = .error
        Purchases.configure(withAPIKey: "appl_EBunUrcqZnwxIXTPXhGamINMera")
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.showingOnboarding {
                    OnboardingView()
                        .transition(.opacity)
                } else if !appState.subscriptionChecked {
                    // First entitlement check still in flight.
                    AppColor.background.ignoresSafeArea()
                } else if !appState.isSubscriber {
                    // Hard paywall: no free use after onboarding.
                    SubscriptionPaywallView(
                        onSubscribe: { appState.completeSubscription(customerInfo: $0) },
                        onDismiss: {},
                        isHardPaywall: true
                    )
                    .transition(.opacity)
                } else {
                    MainTabView()
                        .transition(.opacity)
                }
            }
            .environmentObject(appState)
            .preferredColorScheme(appState.currentTheme.colorScheme)
            .modelContainer(for: SavedCaption.self)
            .animation(.easeInOut(duration: 0.35), value: appState.showingOnboarding)
            // The paywall is a cover over the app, not a replacement for it.
            // v1.0 swapped the whole root view out and force-quit on dismiss, so
            // non-subscribers never reached the product at all.
            .fullScreenCover(isPresented: $appState.showingPaywall) {
                SubscriptionPaywallView(
                    onSubscribe: { appState.completeSubscription(customerInfo: $0) },
                    onDismiss: { appState.dismissPaywall() }
                )
                .environmentObject(appState)
            }
        }
    }
}
