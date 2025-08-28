import SwiftUI
import RevenueCat
import RevenueCatUI
import UIKit

struct HardPaywallView: View {
    @EnvironmentObject var appState: AppState
    let onSubscribe: (CustomerInfo) -> Void
    let onExitApp: () -> Void
    @State private var isCheckingSubscription = false
    @State private var offering: Offering?
    @State private var isLoadingOffering = true
    
    var body: some View {
        Group {
            if isLoadingOffering {
                ProgressView("Loading...")
                    .progressViewStyle(CircularProgressViewStyle())
                    .scaleEffect(1.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black)
            } else if let offering = offering {
                PaywallView(offering: offering)
                    .background(
                        // Apply your app's beautiful gradient background behind the paywall
                        appState.onboardingGradient
                            .ignoresSafeArea(.all)
                    )
                    .onPurchaseCompleted { customerInfo in
                        print("✅ Purchase completed successfully!")
                        print("✅ Active entitlements: \(customerInfo.entitlements.active.keys)")
                        onSubscribe(customerInfo)
                    }
                    .onPurchaseFailure { error in
                        print("Purchase failed: \(error)")
                    }
                    .onRestoreCompleted { customerInfo in
                        print("🔄 Restore completed!")
                        print("🔄 Active entitlements: \(customerInfo.entitlements.active.keys)")
                        if !customerInfo.entitlements.active.isEmpty {
                            onSubscribe(customerInfo)
                        } else {
                            print("⚠️ No active entitlements found after restore")
                        }
                    }
                    .onRestoreFailure { error in
                        print("Restore failed: \(error)")
                    }
                    .onRequestedDismissal {
                        print("⚠️ Paywall dismissal requested")
                        // Check if user is now subscribed before exiting
                        Task {
                            do {
                                let customerInfo = try await Purchases.shared.customerInfo()
                                await MainActor.run {
                                    if !customerInfo.entitlements.active.isEmpty {
                                        print("✅ User is subscribed after dismissal request - redirecting to app")
                                        onSubscribe(customerInfo)
                                    } else {
                                        print("❌ User is not subscribed - exiting app")
                                        onExitApp()
                                    }
                                }
                            } catch {
                                print("❌ Error checking subscription status: \(error)")
                                onExitApp()
                            }
                        }
                    }
            } else {
                // Error state - retry loading
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.red)
                    
                    Text("Unable to load subscription options")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("Please check your internet connection and try again.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Button("Retry") {
                        loadOffering()
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(.blue, in: RoundedRectangle(cornerRadius: 12))
                    
                    Button("Exit App") {
                        onExitApp()
                    }
                    .font(.subheadline)
                    .foregroundColor(.red)
                    .padding(.top, 20)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    appState.onboardingGradient
                        .ignoresSafeArea(.all)
                )
            }
        }
        .interactiveDismissDisabled(true)
        .onAppear {
            loadOffering()
            checkSubscriptionStatus()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            checkSubscriptionStatus()
        }
    }
    
    private func loadOffering() {
        isLoadingOffering = true
        
        Task {
            do {
                let offerings = try await Purchases.shared.offerings()
                await MainActor.run {
                    // First try to get the specific offering by identifier
                    if let specificOffering = offerings.offering(identifier: "default") {
                        self.offering = specificOffering
                        print("Successfully loaded offering: default")
                    } else if let currentOffering = offerings.current {
                        // Fallback to current offering if "default" is not found
                        self.offering = currentOffering
                        print("Using current offering: \(currentOffering.identifier)")
                    } else {
                        print("No offerings available")
                        self.offering = nil
                    }
                    self.isLoadingOffering = false
                }
            } catch {
                print("Failed to load offerings: \(error)")
                await MainActor.run {
                    self.offering = nil
                    self.isLoadingOffering = false
                }
            }
        }
    }
    
    private func checkSubscriptionStatus() {
        guard !isCheckingSubscription else { return }
        isCheckingSubscription = true
        print("🔍 Checking subscription status...")
        
        Task {
            do {
                let customerInfo = try await Purchases.shared.customerInfo()
                await MainActor.run {
                    print("🔍 Found \(customerInfo.entitlements.active.count) active entitlements")
                    if !customerInfo.entitlements.active.isEmpty {
                        print("✅ User is already subscribed - redirecting to app")
                        onSubscribe(customerInfo)
                    } else {
                        print("ℹ️ User is not subscribed - staying on paywall")
                    }
                    isCheckingSubscription = false
                }
            } catch {
                print("❌ Error checking subscription status: \(error)")
                await MainActor.run {
                    isCheckingSubscription = false
                }
            }
        }
    }
}

#Preview {
    HardPaywallView(
        onSubscribe: { _ in },
        onExitApp: { }
    )
    .environmentObject(AppState())
}