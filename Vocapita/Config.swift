import Foundation

/// App configuration.
///
/// ⚠️ NO API KEYS LIVE IN THIS FILE — OR ANYWHERE IN THE APP.
/// Anything compiled into the binary can be extracted from the IPA by anyone
/// who downloads the app. v1.0 shipped a live OpenAI key this way.
///
/// All OpenAI calls now go through our own backend proxy, which holds the key
/// server-side and enforces per-device rate limits. The model choice also lives
/// server-side so it can be changed without shipping an app update.
struct Config {

    /// Base URL of the Cloud Functions proxy.
    /// Set this to the deployed function URL before archiving.
    static let proxyBaseURL = "https://us-central1-voice-to-caption-proxy.cloudfunctions.net"

    static let transcribeEndpoint = "/transcribe"
    static let captionEndpoint = "/caption"
    static let translateEndpoint = "/translate"

    /// Stable per-install identifier, sent to the proxy for abuse rate-limiting.
    /// Not tied to any personal data; regenerates if the app is deleted.
    static var deviceID: String {
        let key = "vocapita.deviceID"
        if let existing = UserDefaults.standard.string(forKey: key) { return existing }
        let new = UUID().uuidString
        UserDefaults.standard.set(new, forKey: key)
        return new
    }

    /// True once a real proxy URL has been configured.
    static var isProxyConfigured: Bool {
        !proxyBaseURL.contains("REPLACE-ME")
    }
}
