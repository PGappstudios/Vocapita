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
