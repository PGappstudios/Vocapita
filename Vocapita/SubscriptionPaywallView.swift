import SwiftUI
import RevenueCat

/// Custom native paywall. Dismissible as a sheet; not as the root hard paywall.
///
/// Replaces v1.0's `HardPaywallView`, which force-quit the app via `exit(0)` if
/// the user closed it, and the stock RevenueCat template. Purchases still go
/// through RevenueCat — only the UI is ours, so copy, ordering, the trial
/// emphasis and the savings badge are all tunable without a dashboard round-trip.
struct SubscriptionPaywallView: View {
    @EnvironmentObject var appState: AppState

    let onSubscribe: (CustomerInfo) -> Void
    let onDismiss: () -> Void
    var isHardPaywall: Bool = false

    @State private var plans: [Plan] = []
    @State private var selected: Plan?

    /// The real App Store product ids. Used only as a FALLBACK: if the
    /// RevenueCat offering is missing or misconfigured, the paywall loads these
    /// directly rather than showing an error screen and selling nothing.
    private static let fallbackProductIDs = ["vc_9999_1y", "vc_399_1w"]
    @State private var loadState: LoadState = .loading
    @State private var isPurchasing = false
    @State private var errorMessage: String?

    private enum LoadState { case loading, loaded, failed }

    // Update these to your real URLs before shipping.

    var body: some View {
        ZStack {
            background

            switch loadState {
            case .loading: loadingView
            case .failed:  errorView
            case .loaded:  paywallContent
            }

            topScrim
            if !isHardPaywall { closeButton }
        }
        .task { await loadOffering() }
    }

    // MARK: - Chrome

    private var background: some View {
        ZStack {
            AppColor.background

            // A soft coral bloom behind the header. Enough to mark this as a
            // moment, without going dark and breaking the app's warmth.
            RadialGradient(
                colors: [AppColor.coral.opacity(0.16), AppColor.coral.opacity(0)],
                center: .topLeading, startRadius: 0, endRadius: 520
            )
        }
        .ignoresSafeArea()
    }

    /// Content scrolling under the status bar collided with the clock. A short
    /// fade in the background colour hides it without a heavy blur bar.
    private var topScrim: some View {
        VStack(spacing: 0) {
            LinearGradient(
                colors: [AppColor.background, AppColor.background.opacity(0)],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 62)
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)

            Spacer()
        }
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
                        .foregroundStyle(AppColor.inkSoft)
                        .frame(width: 32, height: 32)
                        .background(AppColor.surface, in: Circle())
                        .overlay(Circle().stroke(AppColor.hairline, lineWidth: 1))
                }
                .accessibilityLabel("Close")
            }
            Spacer()
        }
        .padding(.top, 8)
        .padding(.trailing, 16)
    }

    private var loadingView: some View {
        ProgressView().tint(AppColor.coral).scaleEffect(1.3)
    }

    // MARK: - Main content

    private var paywallContent: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 26) {
                    header
                    if appState.estimatedHoursPerYear > 0 { paybackCard }
                    features
                    if selected?.hasFreeTrial == true { trialTimeline }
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
                    .fill(AppColor.heroGradient)
                    .frame(width: 72, height: 72)
                Image(systemName: "waveform")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(.white)
            }

            Text(headline)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(AppColor.ink)
                .multilineTextAlignment(.center)

            Text(subheadline)
                .font(.system(size: 15))
                .foregroundStyle(AppColor.inkSoft)
                .multilineTextAlignment(.center)
        }
    }

    /// Copy adapts to *why* the paywall appeared. Someone who just burned their
    /// last free caption converts on different words than someone browsing.
    private var headline: String {
        let name = appState.userName.isEmpty ? "" : ", \(appState.userName)"
        switch appState.paywallTrigger {
        // Reads the constant rather than spelling the number out, so changing
        // the allowance can never leave the copy lying.
        case .outOfCredits:    return "That's your \(AppState.freeGenerationLimit) free ones\(name)"
        case .userTapped:      return "Go unlimited"
        case .afterOnboarding: return "Ready when you are\(name)"
        }
    }

    private var subheadline: String {
        switch appState.paywallTrigger {
        case .outOfCredits:
            return "Keep going — unlimited captions, messages and emails."
        case .userTapped, .afterOnboarding:
            return "Speak once. Get something ready to send, every time."
        }
    }

    /// Closes with the user's OWN number from onboarding rather than a generic
    /// pitch. They worked this figure out themselves twenty screens ago, so it
    /// lands as a reminder, not a claim.
    private var paybackCard: some View {
        VStack(spacing: 6) {
            Text("You told us captions cost you")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(AppColor.inkSoft)

            Text("\(appState.estimatedHoursPerYear) hours a year")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(AppColor.inkSoft)
                .strikethrough(true, color: AppColor.inkFaint)

            Text("Take back about \(appState.estimatedHoursSaved) of them")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(AppColor.mint)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 16)
        .background(AppColor.surface, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppColor.hairline, lineWidth: 1))
    }

    /// Spelling out exactly what happens and when is what removes the hesitation
    /// on a free trial — people decline because they expect to be caught out by
    /// a silent charge, not because they dislike the product.
    private var trialTimeline: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("HOW YOUR FREE TRIAL WORKS")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(AppColor.inkFaint)
                .tracking(0.9)
                .padding(.bottom, 14)

            timelineRow(icon: "lock.open.fill",
                        title: "Today",
                        detail: "Full access to everything. You are not charged.",
                        isLast: false)
            timelineRow(icon: "checkmark.circle.fill",
                        title: "After \(selected?.product.freeTrialDays ?? 0) days",
                        detail: "Your subscription starts, unless you cancel at least 24 hours before.",
                        isLast: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(AppColor.surface, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppColor.hairline, lineWidth: 1))
    }

    private func timelineRow(icon: String, title: String, detail: String, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: 13) {
            VStack(spacing: 0) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 26, height: 26)
                    .background(AppColor.coral, in: Circle())

                if !isLast {
                    Rectangle()
                        .fill(AppColor.hairline)
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(minHeight: isLast ? 26 : 54)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppColor.ink)
                Text(detail)
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(AppColor.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, isLast ? 0 : 12)

            Spacer(minLength: 0)
        }
    }

    private var features: some View {
        VStack(alignment: .leading, spacing: 16) {
            featureRow("infinity", "Post as often as you want", "No counting what's left.")
            featureRow("envelope.fill", "Emails and messages too", "Not just captions — the whole daily pile.")
            featureRow("slider.horizontal.3", "Sounds like you", "Pick the tone, edit any word before it goes.")
            featureRow("globe", "Speak your language", "Talk in yours, post in yours.")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func featureRow(_ icon: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColor.coral)
                .frame(width: 26, height: 26)
                .background(AppColor.coral.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColor.ink)
                Text(detail)
                    .font(.system(size: 13))
                    .foregroundStyle(AppColor.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: - Plans

    private var planCards: some View {
        VStack(spacing: 10) {
            ForEach(plans) { plan in
                PlanCard(
                    plan: plan,
                    isSelected: selected?.id == plan.id,
                    savingsBadge: savingsBadge(for: plan)
                )
                .onTapGesture {
                    HapticManager.shared.lightImpact()
                    withAnimation(.easeOut(duration: 0.15)) { selected = plan }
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
                    .foregroundStyle(AppColor.coral)
                    .multilineTextAlignment(.center)
            }

            Button(action: purchase) {
                ZStack {
                    if isPurchasing {
                        ProgressView().tint(.white)
                    } else {
                        Text(ctaTitle)
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    AppColor.heroGradient,
                    in: RoundedRectangle(cornerRadius: 18)
                )
                .shadow(color: AppColor.coral.opacity(0.35), radius: 16, y: 6)
            }
            .disabled(isPurchasing || selected == nil)

            if selected?.hasFreeTrial == true {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 11))
                    Text("No charge today · Cancel any time")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                }
                .foregroundStyle(AppColor.mint)
            }

            Text(renewalDisclosure)
                .font(.system(size: 11))
                .foregroundStyle(AppColor.inkFaint)
                .multilineTextAlignment(.center)

            HStack(spacing: 18) {
                Button("Restore") { Task { await restore() } }
                Link("Terms", destination: AppLinks.terms)
                Link("Privacy", destination: AppLinks.privacy)
            }
            .font(.system(size: 12))
            .foregroundStyle(AppColor.inkSoft)
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 10)
    }

    private var ctaTitle: String {
        guard let selected else { return "Continue" }
        return selected.hasFreeTrial ? "Start \(selected.product.freeTrialDays)-Day Free Trial" : "Continue"
    }

    /// Required by App Store Review guideline 3.1.2 — price, duration and
    /// auto-renewal must be stated on the paywall itself.
    private var renewalDisclosure: String {
        guard let selected else { return "" }
        let price = selected.product.localizedPriceString
        let period = selected.periodDescription
        if selected.hasFreeTrial {
            return "\(selected.product.freeTrialDays) days free, then \(price)/\(period). Auto-renews until cancelled. Cancel anytime in Settings."
        }
        return "\(price)/\(period). Auto-renews until cancelled. Cancel anytime in Settings."
    }

    private var errorView: some View {
        VStack(spacing: 20) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 44))
                .foregroundStyle(AppColor.coral)

            Text("Couldn't load plans")
                .font(AppFont.title(21))
                .foregroundStyle(AppColor.ink)

            Text("Check your connection and try again.")
                .font(AppFont.body(15))
                .foregroundStyle(AppColor.inkSoft)
                .multilineTextAlignment(.center)

            Button("Try Again") { Task { await loadOffering() } }
                .font(AppFont.headline(16))
                .foregroundStyle(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(AppColor.heroGradient, in: Capsule())

            // Previously an "Exit App" button. Now the user just carries on.
            if !isHardPaywall {
                Button("Continue for now") { onDismiss() }
                    .font(AppFont.label(15))
                    .foregroundStyle(AppColor.inkSoft)
            }
        }
        .padding(32)
    }

    // MARK: - Savings badge

    /// Percentage saved versus the shortest-period package, so the annual plan
    /// sells itself. Returns nil when there's nothing to compare against.
    private func savingsBadge(for plan: Plan) -> String? {
        // Compare against the most expensive plan per month (typically weekly).
        // That plan itself never gets a badge; everything cheaper shows its saving.
        guard plans.count > 1,
              let dearest = plans.max(by: { $0.normalizedMonthlyPrice < $1.normalizedMonthlyPrice }),
              dearest.id != plan.id,
              dearest.normalizedMonthlyPrice > 0 else { return nil }

        let ratio = (plan.normalizedMonthlyPrice as NSDecimalNumber).doubleValue
                  / (dearest.normalizedMonthlyPrice as NSDecimalNumber).doubleValue
        let saving = 1 - ratio
        guard saving > 0.05 else { return nil }
        return "SAVE \(Int((saving * 100).rounded()))%"
    }

    // MARK: - Actions

    private func loadOffering() async {
        loadState = .loading

        if let fromOffering = await plansFromOffering(), !fromOffering.isEmpty {
            apply(fromOffering)
            return
        }

        // Offering missing or empty — go straight to the products.
        let direct = await Purchases.shared.products(Self.fallbackProductIDs)
        if !direct.isEmpty {
            apply(direct.map { Plan(package: nil, product: $0) })
            return
        }

        loadState = .failed
    }

    private func plansFromOffering() async -> [Plan]? {
        guard let offerings = try? await Purchases.shared.offerings(),
              let offering = offerings.offering(identifier: "default") ?? offerings.current,
              !offering.availablePackages.isEmpty else { return nil }
        return offering.availablePackages.map { Plan(package: $0, product: $0.storeProduct) }
    }

    private func apply(_ loaded: [Plan]) {
        // Cheapest per month first, so the annual plan leads and is preselected.
        plans = loaded.sorted { $0.normalizedMonthlyPrice < $1.normalizedMonthlyPrice }
        selected = plans.first
        loadState = .loaded
    }

    private func purchase() {
        guard let plan = selected, !isPurchasing else { return }
        isPurchasing = true
        errorMessage = nil
        HapticManager.shared.buttonTap()

        Task {
            do {
                // A plan loaded from an offering purchases as a package so
                // RevenueCat keeps its offering attribution; a fallback plan has
                // no package and purchases the product directly.
                let result = if let package = plan.package {
                    try await Purchases.shared.purchase(package: package)
                } else {
                    try await Purchases.shared.purchase(product: plan.product)
                }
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
    let plan: Plan
    let isSelected: Bool
    let savingsBadge: String?

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 21))
                .foregroundStyle(isSelected ? AppColor.coral : AppColor.hairline)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(plan.planTitle)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppColor.ink)

                    if let savingsBadge {
                        Text(savingsBadge)
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(AppColor.mint, in: Capsule())
                    }
                }

                Text(plan.priceSubtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(AppColor.inkSoft)
            }

            Spacer(minLength: 0)

            Text(plan.product.localizedPriceString)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(AppColor.ink)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isSelected ? AppColor.coral.opacity(0.08) : AppColor.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isSelected ? AppColor.coral : AppColor.hairline,
                        lineWidth: isSelected ? 2 : 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Plan

/// One purchasable option on the paywall.
///
/// Wraps either a RevenueCat `Package` (the normal path) or a bare
/// `StoreProduct` loaded by id (the fallback), so the UI does not care which
/// route the plan arrived by.
struct Plan: Identifiable {
    let package: Package?
    let product: StoreProduct

    var id: String { product.productIdentifier }

    var hasFreeTrial: Bool { product.hasFreeTrial }
    var periodDescription: String { product.periodDescription }
    var planTitle: String { product.planTitle }
    var priceSubtitle: String { product.priceSubtitle }
    var normalizedMonthlyPrice: Decimal { product.normalizedMonthlyPrice }
}

// MARK: - StoreProduct helpers

extension StoreProduct {
    /// The studio sells no free trials (Pedro, 2026-11-26), so trial copy is
    /// never shown even if an introductory offer were left on a product.
    var hasFreeTrial: Bool { false }

    /// Read from the store, never typed: the plans have different trials
    /// (yearly 1 week, weekly 3 days).
    var freeTrialDays: Int {
        guard let period = introductoryDiscount?.subscriptionPeriod else { return 0 }
        switch period.unit {
        case .day:   return period.value
        case .week:  return period.value * 7
        case .month: return period.value * 30
        case .year:  return period.value * 365
        @unknown default: return 0
        }
    }

    var periodDescription: String {
        guard let period = subscriptionPeriod else { return "period" }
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
        default:      return localizedTitle
        }
    }

    var priceSubtitle: String {
        if hasFreeTrial { return "\(freeTrialDays) days free, then \(localizedPriceString)" }
        return "Billed \(periodDescription)ly"
    }

    /// Price normalised to a monthly figure so plans of different lengths can be
    /// compared for the savings badge and for sort order.
    var normalizedMonthlyPrice: Decimal {
        guard let period = subscriptionPeriod else { return price }
        let price = self.price
        switch period.unit {
        case .day:   return price * Decimal(30) / Decimal(max(period.value, 1))
        case .week:  return price * Decimal(4) / Decimal(max(period.value, 1))
        case .month: return price / Decimal(max(period.value, 1))
        case .year:  return price / Decimal(12 * max(period.value, 1))
        @unknown default: return price
        }
    }
}
