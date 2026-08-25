import Foundation

/// Talks to our own backend proxy, never directly to OpenAI.
///
/// The app sends *structured parameters* (text, platform, tone) — never a raw
/// prompt. That way the proxy cannot be abused as a free general-purpose LLM
/// endpoint by anyone who reverse-engineers the app.
final class ChatGPTService {
    static let shared = ChatGPTService()
    private init() {}

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60
        config.timeoutIntervalForResource = 120
        return URLSession(configuration: config)
    }()

    // MARK: - Transcription

    func transcribeAudio(from audioURL: URL) async throws -> String {
        #if DEBUG
        // Lets the whole UI be built and reviewed before the backend exists.
        // Release builds always throw .proxyNotConfigured instead — a shipped
        // app must never invent a transcript.
        if !Config.isProxyConfigured { return try await SampleContent.transcript() }
        #endif
        guard Config.isProxyConfigured else { throw ChatGPTError.proxyNotConfigured }

        let audioData: Data
        do {
            audioData = try Data(contentsOf: audioURL)
        } catch {
            throw ChatGPTError.noAudioData
        }
        guard !audioData.isEmpty else { throw ChatGPTError.noAudioData }

        let url = URL(string: Config.proxyBaseURL + Config.transcribeEndpoint)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(Config.deviceID, forHTTPHeaderField: "X-Device-ID")

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        body.appendFormField(boundary: boundary, name: "file",
                             filename: "audio.m4a", mimeType: "audio/m4a", data: audioData)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        let data = try await perform(request)
        let decoded = try decode(TranscriptionResponse.self, from: data)
        let text = decoded.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw ChatGPTError.emptyTranscription }
        return text
    }

    // MARK: - Caption generation

    func generate(from text: String,
                  for platform: SocialMediaPlatform,
                  tone: CaptionTone = .auto,
                  topics: [String] = [],
                  language: OutputLanguage = .auto) async throws -> GeneratedText {
        #if DEBUG
        if !Config.isProxyConfigured {
            return try await SampleContent.generated(for: platform, tone: tone)
        }
        #endif
        guard Config.isProxyConfigured else { throw ChatGPTError.proxyNotConfigured }

        let url = URL(string: Config.proxyBaseURL + Config.captionEndpoint)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(Config.deviceID, forHTTPHeaderField: "X-Device-ID")
        request.httpBody = try JSONEncoder().encode(
            CaptionRequest(text: text,
                           platform: platform.rawValue,
                           kind: platform.outputKind.rawValue,
                           tone: tone.rawValue,
                           topics: topics,
                           language: language.promptName)
        )

        let data = try await perform(request)
        let decoded = try decode(CaptionResponse.self, from: data)
        return GeneratedText(
            subject: decoded.subject?.strippingWrappingQuotes(),
            body: decoded.caption.strippingWrappingQuotes()
        )
    }

    // MARK: - Back-translation

    /// Translates a finished post back into the language the user actually
    /// spoke, so they can check what they are about to publish.
    ///
    /// The original transcript is the reference, so no language detection or
    /// locale guessing is involved — whatever they spoke is the target.
    func backTranslate(_ text: String, spokenOriginal: String) async throws -> String {
        #if DEBUG
        if !Config.isProxyConfigured {
            try await Task.sleep(for: .seconds(1))
            return "Acabei de voltar da melhor caminhada matinal à beira do rio. Sem podcast, sem telemóvel."
        }
        #endif
        guard Config.isProxyConfigured else { throw ChatGPTError.proxyNotConfigured }

        let url = URL(string: Config.proxyBaseURL + Config.translateEndpoint)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(Config.deviceID, forHTTPHeaderField: "X-Device-ID")
        request.httpBody = try JSONEncoder().encode(
            TranslateRequest(text: text, referenceText: spokenOriginal)
        )

        let data = try await perform(request)
        return try decode(TranslateResponse.self, from: data).text
    }

    // MARK: - Shared plumbing

    private func perform(_ request: URLRequest) async throws -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError where error.code == .notConnectedToInternet {
            throw ChatGPTError.offline
        } catch let error as URLError where error.code == .timedOut {
            throw ChatGPTError.timedOut
        }

        guard let http = response as? HTTPURLResponse else { throw ChatGPTError.invalidResponse }

        switch http.statusCode {
        case 200:
            return data
        case 429:
            throw ChatGPTError.rateLimited
        case 500...599:
            throw ChatGPTError.serverUnavailable
        default:
            let message = (try? decode(ProxyErrorResponse.self, from: data))?.error
                ?? "Something went wrong. Please try again."
            throw ChatGPTError.apiError(http.statusCode, message)
        }
    }

    private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            throw ChatGPTError.invalidResponse
        }
    }
}

// MARK: - Tone

/// User-facing caption tone. `.auto` lets the model pick based on the platform.
enum CaptionTone: String, CaseIterable, Identifiable {
    case auto, funny, professional, story, hook, inspirational
    case friendly, direct, apologetic

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .auto: return "Auto"
        case .funny: return "Funny"
        case .professional: return "Professional"
        case .story: return "Story"
        case .hook: return "Hook"
        case .inspirational: return "Inspirational"
        case .friendly: return "Friendly"
        case .direct: return "Short & direct"
        case .apologetic: return "Apologetic"
        }
    }

    var iconName: String {
        switch self {
        case .auto: return "wand.and.stars"
        case .funny: return "face.smiling"
        case .professional: return "briefcase"
        case .story: return "book"
        case .hook: return "bolt"
        case .inspirational: return "sparkles"
        case .friendly: return "hand.wave"
        case .direct: return "arrow.right.to.line"
        case .apologetic: return "heart.text.square"
        }
    }
}

// MARK: - Wire models

private struct CaptionRequest: Encodable {
    let text: String
    let platform: String
    let kind: String
    let tone: String
    let topics: [String]
    let language: String
}

private struct CaptionResponse: Decodable {
    let caption: String
    /// Only present when kind == "email".
    let subject: String?
}

/// What came back. `subject` is nil for everything except email.
struct GeneratedText {
    let subject: String?
    let body: String

    /// Subject and body together, for copying an email in one go.
    var combined: String {
        guard let subject, !subject.isEmpty else { return body }
        return "Subject: \(subject)\n\n\(body)"
    }
}

private struct TranscriptionResponse: Decodable {
    let text: String
}

private struct TranslateRequest: Encodable {
    let text: String
    let referenceText: String
}

private struct TranslateResponse: Decodable {
    let text: String
}

private struct ProxyErrorResponse: Decodable {
    let error: String
}

// MARK: - Errors

enum ChatGPTError: Error, LocalizedError {
    case invalidResponse
    case apiError(Int, String)
    case noAudioData
    case emptyTranscription
    case offline
    case timedOut
    case rateLimited
    case serverUnavailable
    case proxyNotConfigured

    /// Short, human message. Never leaks status codes or server internals to users.
    var errorDescription: String? {
        switch self {
        case .invalidResponse, .apiError:
            return "Something went wrong. Please try again."
        case .noAudioData:
            return "That recording came out empty. Try again and speak a little longer."
        case .emptyTranscription:
            return "We couldn't hear anything. Try again somewhere quieter."
        case .offline:
            return "You're offline. Reconnect and try again."
        case .timedOut:
            return "That took too long. Check your connection and try again."
        case .rateLimited:
            return "Whoa, slow down! Give it a few seconds and try again."
        case .serverUnavailable:
            return "Our servers are having a moment. Try again shortly."
        case .proxyNotConfigured:
            return "The app isn't configured yet. Please update to the latest version."
        }
    }
}

// MARK: - Helpers

private extension Data {
    mutating func appendFormField(boundary: String, name: String, filename: String,
                                  mimeType: String, data: Data) {
        append("--\(boundary)\r\n".data(using: .utf8)!)
        append("Content-Disposition: form-data; name=\"\(name)\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
        append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        append(data)
        append("\r\n".data(using: .utf8)!)
    }
}

private extension String {
    func strippingWrappingQuotes() -> String {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count > 1, trimmed.hasPrefix("\""), trimmed.hasSuffix("\"") else { return trimmed }
        return String(trimmed.dropFirst().dropLast())
    }
}


#if DEBUG
/// Canned content for building the UI before the backend is deployed.
///
/// Compiled out of release builds entirely. If this ever ships, the app would
/// be showing people writing they did not ask for, so it stays behind #if DEBUG
/// and never gains a runtime flag.
enum SampleContent {

    static func transcript() async throws -> String {
        try await Task.sleep(for: .seconds(1.2))
        return "Just got back from the best morning walk down by the river. No podcast, no phone, just walking. I should really start doing this every day."
    }

    static func generated(for platform: SocialMediaPlatform,
                          tone: CaptionTone) async throws -> GeneratedText {
        try await Task.sleep(for: .seconds(1.4))

        switch platform.outputKind {
        case .email:
            return GeneratedText(
                subject: "Quick note on the morning walk idea",
                body: """
                Hi there,

                I wanted to share something small that has made a real difference this week. I have started walking down by the river first thing, before opening my laptop, and the change in how the rest of the day goes has been hard to ignore.

                No podcast, no phone. Just half an hour of walking.

                Worth a try if your mornings have been feeling as crowded as mine were.

                Best,
                """
            )

        case .message:
            return GeneratedText(
                subject: nil,
                body: "Just got back from the best walk by the river ☀️ No phone, no podcast, just walking. Honestly might make it a daily thing."
            )

        case .video:
            return GeneratedText(
                subject: "I Walked Every Morning For 30 Days — Here's What Changed",
                body: """
                For a month I swapped my morning scroll for a walk by the river. No podcast, no phone, just walking.

                In this video I go through what actually changed, what didn't, and whether it's worth your time.

                00:00 Why I started
                01:24 Week one
                04:10 What surprised me

                #morningroutine #habits #walking
                """
            )

        case .listing:
            return GeneratedText(
                subject: "Handmade Ceramic Mug — Speckled Cream, 300ml",
                body: """
                • Thrown and glazed by hand, so no two are identical
                • 300ml — a proper mugful, not a thimble
                • Dishwasher and microwave safe
                • Ships worldwide in plastic-free packaging

                A everyday mug made to be used, not admired on a shelf. The speckled cream glaze softens with use and the handle is sized for a whole hand rather than two fingers.
                """
            )

        case .caption:
            let hashtags = platform.recommendedHashtags > 0
                ? "\n\n#morningwalk #riverside #slowliving #dailyhabits"
                : ""
            let opener = tone == .hook
                ? "The best thing I did today happened before 8am."
                : "Best decision I made today happened before 8am ☀️"
            return GeneratedText(
                subject: nil,
                body: opener + """


                Just a walk by the river. No podcast, no phone. Turns out my head clears up when I stop filling it.

                Small habit, big difference.
                """ + hashtags
            )
        }
    }
}
#endif
