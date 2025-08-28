//
//  VocapitaApp.swift
//  Vocapita
//
//  Created by Pedro Gregorio on 23/07/2025.
//

import SwiftUI
import RevenueCat

@main
struct VocapitaApp: App {
    @StateObject private var appState = AppState()
    
    init() {
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: "appl_EBunUrcqZnwxIXTPXhGamINMera")
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.showingOnboarding {
                    OnboardingView()
                        .environmentObject(appState)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)
                        ))
                } else if appState.showingPaywall {
                    HardPaywallView(
                        onSubscribe: { customerInfo in
                            appState.completeSubscription(customerInfo: customerInfo)
                        },
                        onExitApp: {
                            appState.dismissPaywallAndExitApp()
                        }
                    )
                    .environmentObject(appState)
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom),
                        removal: .move(edge: .bottom)
                    ))
                } else {
                    // Show main app for both subscribers and free users with usage limits
                    MainTabView()
                        .environmentObject(appState)
                        .preferredColorScheme(appState.currentTheme.colorScheme)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)
                        ))
                }
            }
            .animation(.easeInOut(duration: 0.5), value: appState.showingOnboarding)
            .animation(.easeInOut(duration: 0.5), value: appState.showingPaywall)
            .animation(.easeInOut(duration: 0.5), value: appState.isSubscriber)
        }
    }
}
