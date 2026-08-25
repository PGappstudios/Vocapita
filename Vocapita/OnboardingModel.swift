import Foundation
import SwiftUI

/// Everything the onboarding story collects.
///
/// Built on the Mau Baron / Prayer Lock structure: introduction → climax →
/// conclusion. The questions are not here so the app can learn about the user —
/// they are here so the user learns about themselves and arrives at the problem
/// on their own, before the paywall ever appears.
@MainActor
final class OnboardingModel: ObservableObject {

    @Published var step: Int = 0

    // Act 1 — the setup for the bombshell
    @Published var name: String = ""
    @Published var postFrequency: PostFrequency?
    @Published var minutesPerCaption: CaptionTime?

    // Act 1 — the question bank
    @Published var blockers: Set<String> = []
    @Published var topics: Set<String> = []
    @Published var platform: SocialMediaPlatform?
    @Published var language: OutputLanguage = .deviceDefault
    @Published var persona: OnboardingPersona?
    @Published var goal: String?

    // Act 3
    @Published var commitment: Commitment?

    var firstName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "friend" : trimmed
    }

    // MARK: - The bombshell

    /// Hours per year this user currently spends writing captions, from their
    /// own two answers. We don't tell them they have a problem — we show them
    /// the arithmetic and let them reach the conclusion themselves.
    var hoursPerYear: Int {
        guard let postFrequency, let minutesPerCaption else { return 0 }
        let perYear = Double(postFrequency.postsPerWeek) * 52.0 * minutesPerCaption.midpointMinutes
        return max(1, Int((perYear / 60).rounded()))
    }

    var daysPerYearPhrase: String {
        let hours = hoursPerYear
        if hours >= 24 {
            let days = Double(hours) / 24.0
            return String(format: "%.1f full days", days)
        }
        return "\(hours) hours"
    }

    /// What they get back. We keep the claim conservative: the app still needs
    /// them to speak and to read the result, so we credit a large saving rather
    /// than the whole figure.
    var hoursSaved: Int { max(1, Int(Double(hoursPerYear) * 0.85)) }
}

// MARK: - Answer types

enum PostFrequency: String, CaseIterable, Identifiable {
    case daily = "Every day"
    case fewTimesWeek = "A few times a week"
    case weekly = "About once a week"
    case wantTo = "I want to, but I don't"

    var id: String { rawValue }

    var postsPerWeek: Int {
        switch self {
        case .daily: return 7
        case .fewTimesWeek: return 3
        case .weekly: return 1
        case .wantTo: return 3   // what they'd post if it weren't such a chore
        }
    }

    var emoji: String {
        switch self {
        case .daily: return "🔥"
        case .fewTimesWeek: return "📅"
        case .weekly: return "🗓️"
        case .wantTo: return "😔"
        }
    }
}

enum CaptionTime: String, CaseIterable, Identifiable {
    case quick = "2–5 minutes"
    case medium = "10–15 minutes"
    case long = "20–30 minutes"
    case giveUp = "So long I give up"

    var id: String { rawValue }

    var midpointMinutes: Double {
        switch self {
        case .quick: return 3.5
        case .medium: return 12.5
        case .long: return 25
        case .giveUp: return 30
        }
    }

    var emoji: String {
        switch self {
        case .quick: return "⚡"
        case .medium: return "⏳"
        case .long: return "😮‍💨"
        case .giveUp: return "🏳️"
        }
    }
}

enum Commitment: String, CaseIterable, Identifiable {
    case allIn = "I'm all in"
    case ready = "Ready to give it a real go"
    case curious = "Just trying it out"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .allIn: return "💪"
        case .ready: return "👍"
        case .curious: return "🤔"
        }
    }

    /// Cialdini: once someone states a commitment, they act consistently with
    /// it. The reply affirms whatever they chose — nobody gets judged.
    func affirmation(name: String) -> String {
        switch self {
        case .allIn:
            return "That's the energy, \(name). People who commit like this are the ones who actually build an audience."
        case .ready:
            return "Perfect, \(name). A real go is all it takes — the whole point is that this stops being work."
        case .curious:
            return "Totally fair, \(name). Try it on a few posts. You'll know within a week whether it's for you."
        }
    }
}

enum OnboardingContent {
    static let blockers = [
        "I never know what to say",
        "It takes way too long",
        "My captions sound boring",
        "Hashtags are a mystery",
        "I overthink every word",
        "I'm not a writer"
    ]

    static let topics = [
        "Everyday life", "Business", "Fitness", "Food", "Travel",
        "Family", "Fashion", "Music", "Sports", "Faith",
        "Pets", "Art", "Tech", "Motivation", "Real estate"
    ]

    static let goals = [
        "Post way more often",
        "Grow my audience",
        "Stop stressing about it",
        "Get my business seen"
    ]
}


// MARK: - Who's using this

/// The app serves several quite different people, and a single pitch serves
/// none of them well. Asking once lets the rest of the onboarding speak to the
/// reason THEY opened it.
enum OnboardingPersona: String, CaseIterable, Identifiable {
    case creator      = "I post as a creator"
    case selling      = "I promote a product or business"
    case ratherTalk   = "I'd just rather talk than type"
    case typingIsHard = "Typing is hard for me"
    case personal     = "Personal posts and messages"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .creator:      return "🎬"
        case .selling:      return "🛍️"
        case .ratherTalk:   return "🗣️"
        case .typingIsHard: return "♿️"
        case .personal:     return "💬"
        }
    }

    /// The line that follows the bombshell, in their terms.
    func bridgeLine(name: String) -> String {
        switch self {
        case .creator:
            return "You shouldn't be spending your best hours on captions, \(name). Post more, write less."
        case .selling:
            return "Every post you skip is a customer who never saw you, \(name). Let's fix the slow part."
        case .ratherTalk:
            return "You already know what you want to say, \(name). You just don't want to type it."
        case .typingIsHard:
            return "Your phone should meet you where you are, \(name). Talking is enough."
        case .personal:
            return "It should take seconds, \(name). Not twenty minutes of staring."
        }
    }

    /// Four moments in a day, written for this person specifically.
    var moments: [(String, String, String, String)] {
        switch self {
        case .creator:
            return [
                ("8:12",  "camera.fill",      "Straight after the shoot",
                 "Caption the reel while the idea is still fresh, not three days later."),
                ("13:40", "globe",            "Reaching further",
                 "Same post, written in English, in front of an audience ten times the size."),
                ("18:30", "bubble.left.fill", "Keeping up",
                 "Answer the comments properly instead of leaving them sitting there."),
                ("21:05", "calendar",         "Tomorrow, tonight",
                 "Line up the next three posts from the sofa.")
            ]
        case .selling:
            return [
                ("8:12",  "shippingbox.fill", "New stock in",
                 "Photograph it, talk about it, post it — before you open the shop."),
                ("13:40", "globe",            "Selling abroad",
                 "Describe the product once. Post it in Spanish, German, whatever you need."),
                ("18:30", "envelope.fill",    "The supplier email",
                 "The one you've been putting off since Monday. Talk it, send it."),
                ("21:05", "megaphone.fill",   "The weekend offer",
                 "Written and scheduled in the time it takes to make tea.")
            ]
        case .typingIsHard:
            return [
                ("8:12",  "hand.wave.fill",   "No keyboard",
                 "Hold one button and speak. That's the whole interaction."),
                ("13:40", "textformat.size",  "Nothing to squint at",
                 "Everything comes back in one place, in large clear text."),
                ("18:30", "envelope.fill",    "The long email",
                 "Say it once. No hunting for keys, no autocorrect fighting you."),
                ("21:05", "checkmark.circle.fill", "Sent, not abandoned",
                 "The message that would have waited a week goes tonight.")
            ]
        case .ratherTalk, .personal:
            return [
                ("8:12",  "figure.walk",      "In the car park",
                 "Post the gym photo before you've got your keys out."),
                ("13:40", "envelope.fill",    "While the kettle boils",
                 "That email you've been putting off since Monday. Talk it, send it."),
                ("18:30", "bubble.left.fill", "Walking home",
                 "Reply to the group chat properly, instead of a thumbs up."),
                ("21:05", "moon.stars.fill",  "On the sofa",
                 "Line up tomorrow's post without opening a laptop.")
            ]
        }
    }
}
