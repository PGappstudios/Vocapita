import SwiftUI
import RevenueCat

/// Custom native paywall. Always dismissible.
///
/// Replaces v1.0's `HardPaywallView`, which force-quit the app via `exit(0)` if
/// the user closed it, and the stock RevenueCat template. Purchases still go
/// through RevenueCat — only the UI is ours, so copy, ordering, the trial
/// emphasis and the savings badge are all tunable without a dashboard round-trip.
struct SubscriptionPaywallView: View {
    @EnvironmentObject var appState: AppState

    let onSubscribe: (CustomerInfo) -> Void
    let onDismiss: () -> Void

    @State private var packages: [Package] = []
    @State private var selected: Package?
    @State private var loadState: LoadState = .loading
    @State private var isPurchasing = false
    @State private var errorMessage: String?

    private enum LoadState { case loading, loaded, failed }

    // Update these to your real URLs before shipping.
    private let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    private let privacyURL = URL(string: "https://www.pgappstudios.com/privacy")!

    var body: some View {
        ZStack {
            background

            switch loadState {
            case .loading: loadingView
            case .failed:  errorView
            case .loaded:  paywallContent
            }

            closeButton
        }
        .task { await loadOffering() }
    }

    // MARK: - Chrome

    private var background: some View {
        LinearGradient(
            colors: [
                Color(red: 0.05, green: 0.04, blue: 0.11),
                Color(red: 0.11, green: 0.07, blue: 0.24),
                Color(red: 0.05, green: 0.04, blue: 0.11)
            ],
            startPoint: .top, endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var closeButton: some View {
        VStack {
            HStack {
                Spacer()
                Button {
                    HapticManager.shared.lightImpact()
                    onDismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white.opacity(0.75))
                        .frame(width: 32, height: 32)
                        .background(.white.opacity(0.12), in: Circle())
                }
                .accessibilityLabel("Close")
            }
            Spacer()
        }
        .padding(.top, 8)
        .padding(.trailing, 16)
    }

    private var loadingView: some View {
        ProgressView().tint(.white).scaleEffect(1.3)
    }

    // MARK: - Main content

    private var paywallContent: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    header
                    features
                    planCards
                }
                .padding(.horizontal, 24)
                .padding(.top, 56)
                // Enough clearance that the last plan card scrolls clear of the
                // pinned CTA instead of sitting half-hidden behind it.
                .padding(.bottom, 40)
            }

            footer
        }
    }

    private var header: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [Color(red: 0.55, green: 0.36, blue: 1.0),
                                                  Color(red: 0.32, green: 0.64, blue: 1.0)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 72, height: 72)
                Image(systemName: "waveform")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(.white)
            }

            Text(headline)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)

            Text(subheadline)
                .font(.system(size: 15))
                .foregroundStyle(.white.opacity(0.65))
                .multilineTextAlignment(.center)
        }
    }

    /// Copy adapts to *why* the paywall appeared. Someone who just burned their
    /// last free caption converts on different words than someone browsing.
    private var headline: String {
        switch appState.paywallTrigger {
        case .outOfCredits:    return "You're out of free captions"
        case .userTapped:      return "Go unlimited"
        case .afterOnboarding: return "Never stare at a blank caption again"
        }
    }

    private var subheadline: String {
        switch appState.paywallTrigger {
        case .outOfCredits:
            return "Unlock unlimited captions and keep the momentum going."
        case .userTapped, .afterOnboarding:
            return "Speak once. Get a post-ready caption for every platform."
        }
    }

    private var features: some View {
        VStack(alignment: .leading, spacing: 16) {
            featureRow("infinity", "Unlimited captions", "No daily caps, no counting.")
            featureRow("square.grid.2x2.fill", "Every platform", "Instagram, TikTok, X, LinkedIn, Threads and more.")
            featureRow("slider.horizontal.3", "Your tone", "Funny, professional, story, hook — you pick.")
            featureRow("globe", "99+ languages", "Speak any language, post in it.")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func featureRow(_ icon: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color(red: 0.55, green: 0.72, blue: 1.0))
                .frame(width: 26, height: 26)
                .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.55))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: - Plans

    private var planCards: some View {
        VStack(spacing: 10) {
            ForEach(packages, id: \.identifier) { package in
                PlanCard(
                    package: package,
                    isSelected: selected?.identifier == package.identifier,
                    savingsBadge: savingsBadge(for: package)
                )
                .onTapGesture {
                    HapticManager.shared.lightImpact()
                    withAnimation(.easeOut(duration: 0.15)) { selected = package }
                }
            }
        }
    }

    // MARK: - Footer

    private var footer: some View {
        VStack(spacing: 12) {
            if let errorMessage {
                Text(errorMessage)
                    .font(.system(size: 13))
                    .foregroundStyle(Color(red: 1.0, green: 0.55, blue: 0.55))
                    .multilineTextAlignment(.center)
            }

            Button(action: purchase) {
                ZStack {
                    if isPurchasing {
                        ProgressView().tint(.black)
                    } else {
                        Text(ctaTitle)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.black)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(.white, in: RoundedRectangle(cornerRadius: 16))
            }
            .disabled(isPurchasing || selected == nil)

            Text(renewalDisclosure)
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.45))
                .multilineTextAlignment(.center)

            HStack(spacing: 18) {
                Button("Restore") { Task { await restore() } }
                Link("Terms", destination: termsURL)
                Link("Privacy", destination: privacyURL)
            }
            .font(.system(size: 12))
            .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 10)
    }

    private var ctaTitle: String {
        guard let selected else { return "Continue" }
        return selected.hasFreeTrial ? "Start 3-Day Free Trial" : "Continue"
    }

    /// Required by App Store Review guideline 3.1.2 — price, duration and
    /// auto-renewal must be stated on the paywall itself.
    private var renewalDisclosure: String {
        guard let selected else { return "" }
        let price = selected.storeProduct.localizedPriceString
        let period = selected.periodDescription
        if selected.hasFreeTrial {
            return "3 days free, then \(price)/\(period). Auto-renews until cancelled. Cancel anytime in Settings."
        }
        return "\(price)/\(period). Auto-renews until cancelled. Cancel anytime in Settings."
    }

    private var errorView: some View {
        VStack(spacing: 20) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 44))
                .foregroundStyle(.white)

            Text("Couldn't load plans")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)

            Text("Check your connection and try again.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)

            Button("Try Again") { Task { await loadOffering() } }
                .font(.headline)
                .foregroundStyle(.black)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(.white, in: Capsule())

            // Previously an "Exit App" button. Now the user just carries on.
            Button("Continue for now") { onDismiss() }
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding(32)
    }

    // MARK: - Savings badge

    /// Percentage saved versus the shortest-period package, so the annual plan
    /// sells itself. Returns nil when there's nothing to compare against.
    private func savingsBadge(for package: Package) -> String? {
        // Compare against the most expensive plan per month (typically weekly).
        // That plan itself never gets a badge; everything cheaper shows its saving.
        guard packages.count > 1,
              let dearest = packages.max(by: { $0.normalizedMonthlyPrice < $1.normalizedMonthlyPrice }),
              dearest.identifier != package.identifier,
              dearest.normalizedMonthlyPrice > 0 else { return nil }

        let ratio = (package.normalizedMonthlyPrice as NSDecimalNumber).doubleValue
                  / (dearest.normalizedMonthlyPrice as NSDecimalNumber).doubleValue
        let saving = 1 - ratio
        guard saving > 0.05 else { return nil }
        return "SAVE \(Int((saving * 100).rounded()))%"
    }

    // MARK: - Actions

    private func loadOffering() async {
        loadState = .loading
        do {
            let offerings = try await Purchases.shared.offerings()
            guard let offering = offerings.offering(identifier: "default") ?? offerings.current,
                  !offering.availablePackages.isEmpty else {
                loadState = .failed
                return
            }
            // Longest period first — the annual plan is the one we want chosen.
            packages = offering.availablePackages.sorted {
                $0.normalizedMonthlyPrice < $1.normalizedMonthlyPrice
            }
            selected = packages.first
            loadState = .loaded
        } catch {
            loadState = .failed
        }
    }

    private func purchase() {
        guard let package = selected, !isPurchasing else { return }
        isPurchasing = true
        errorMessage = nil
        HapticManager.shared.buttonTap()

        Task {
            do {
                let result = try await Purchases.shared.purchase(package: package)
                isPurchasing = false
                if result.userCancelled { return }
                if !result.customerInfo.entitlements.active.isEmpty {
                    HapticManager.shared.success()
                    onSubscribe(result.customerInfo)
                }
            } catch {
                isPurchasing = false
                errorMessage = "Purchase didn't go through. Please try again."
            }
        }
    }

    private func restore() async {
        errorMessage = nil
        do {
            let info = try await Purchases.shared.restorePurchases()
            if info.entitlements.active.isEmpty {
                errorMessage = "No previous purchase found on this Apple ID."
            } else {
                onSubscribe(info)
            }
        } catch {
            errorMessage = "Couldn't restore. Please try again."
        }
    }
}

// MARK: - Plan card

private struct PlanCard: View {
    let package: Package
    let isSelected: Bool
    let savingsBadge: String?

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 21))
                .foregroundStyle(isSelected ? Color(red: 0.55, green: 0.72, blue: 1.0)
                                            : .white.opacity(0.3))

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(package.planTitle)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)

                    if let savingsBadge {
                        Text(savingsBadge)
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Color(red: 0.55, green: 0.95, blue: 0.6), in: Capsule())
                    }
                }

                Text(package.priceSubtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.6))
            }

            Spacer(minLength: 0)

            Text(package.storeProduct.localizedPriceString)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isSelected ? Color.white.opacity(0.12) : Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isSelected ? Color(red: 0.55, green: 0.72, blue: 1.0)
                                   : Color.white.opacity(0.12),
                        lineWidth: isSelected ? 2 : 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Package helpers

extension Package {
    var hasFreeTrial: Bool {
        storeProduct.introductoryDiscount?.paymentMode == .freeTrial
    }

    var periodDescription: String {
        guard let period = storeProduct.subscriptionPeriod else { return "period" }
        switch period.unit {
        case .day:   return period.value == 7 ? "week" : "day"
        case .week:  return "week"
        case .month: return period.value == 12 ? "year" : "month"
        case .year:  return "year"
        @unknown default: return "period"
        }
    }

    var planTitle: String {
        switch periodDescription {
        case "year":  return "Yearly"
        case "month": return "Monthly"
        case "week":  return "Weekly"
        default:      return storeProduct.localizedTitle
        }
    }

    var priceSubtitle: String {
        if hasFreeTrial { return "3 days free, then \(storeProduct.localizedPriceString)" }
        return "Billed \(periodDescription)ly"
    }

    /// Price normalised to a monthly figure so plans of different lengths can be
    /// compared for the savings badge and for sort order.
    var normalizedMonthlyPrice: Decimal {
        guard let period = storeProduct.subscriptionPeriod else { return storeProduct.price }
        let price = storeProduct.price
        switch period.unit {
        case .day:   return price * Decimal(30) / Decimal(max(period.value, 1))
        case .week:  return price * Decimal(4) / Decimal(max(period.value, 1))
        case .month: return price / Decimal(max(period.value, 1))
        case .year:  return price / Decimal(12 * max(period.value, 1))
        @unknown default: return price
        }
    }
}
