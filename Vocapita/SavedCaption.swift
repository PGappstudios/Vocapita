import Foundation
import SwiftData

/// A caption the user generated.
///
/// v1.0 imported SwiftData in four files and never defined a model — every
/// caption was thrown away the moment the sheet closed. That makes the app a
/// one-shot tool with no reason to reopen it, which is a retention problem
/// before it's a feature gap.
@Model
final class SavedCaption {
    var text: String
    var transcript: String
    var platformRaw: String
    var toneRaw: String
    var createdAt: Date
    var isFavorite: Bool

    init(text: String,
         transcript: String,
         platform: SocialMediaPlatform,
         tone: CaptionTone,
         createdAt: Date = .now,
         isFavorite: Bool = false) {
        self.text = text
        self.transcript = transcript
        self.platformRaw = platform.rawValue
        self.toneRaw = tone.rawValue
        self.createdAt = createdAt
        self.isFavorite = isFavorite
    }

    var platform: SocialMediaPlatform {
        SocialMediaPlatform(rawValue: platformRaw) ?? .instagram
    }

    var tone: CaptionTone {
        CaptionTone(rawValue: toneRaw) ?? .auto
    }
}
