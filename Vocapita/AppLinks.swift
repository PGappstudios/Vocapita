import Foundation

/// The app's legal links, in one place.
///
/// App Store review checks that both are reachable from the paywall, so they
/// must never drift. Kept as constants rather than restated as prose inside the
/// app: an in-app copy of a policy goes stale the moment the hosted one is
/// edited, and then the two disagree.
enum AppLinks {
    /// Apple's standard EULA, which is what this app subscribes under.
    static let terms = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!

    static let privacy = URL(string: "https://docs.google.com/document/d/1h780c_kScYPwOH1j2Z2GpD-VRoN7o-ZAmUGniCr-LhY/preview")!

    /// Where Apple sends people to cancel. Handing them this directly is worth
    /// more than a support email — a subscriber who cannot find the cancel
    /// button leaves a one-star review instead.
    static let manageSubscription = URL(string: "https://apps.apple.com/account/subscriptions")!

    static let support = URL(string: "mailto:pgmetastudios@gmail.com?subject=Voice%20to%20Caption")!

    static let studio = URL(string: "https://www.pgappstudios.com/")!
}
