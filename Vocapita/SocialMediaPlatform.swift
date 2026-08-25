import Foundation
import SwiftUI

enum SocialMediaPlatform: String, CaseIterable, Identifiable {
    case facebook = "facebook"
    case instagram = "instagram"
    case twitter = "twitter"
    case threads = "threads"
    case tiktok = "tiktok"
    case linkedin = "linkedin"
    case slack = "slack"
    case email = "email"
    case iosMessages = "iosMessages"
    case microsoftTeams = "microsoftTeams"
    case reddit = "reddit"
    case whatsapp = "whatsapp"
    case youtube = "youtube"
    case pinterest = "pinterest"
    case telegram = "telegram"
    case discord = "discord"
    case googleBusiness = "googleBusiness"
    case productListing = "productListing"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .facebook: return "Facebook"
        case .instagram: return "Instagram"
        case .twitter: return "Twitter/X"
        case .threads: return "Threads"
        case .tiktok: return "TikTok"
        case .linkedin: return "LinkedIn"
        case .slack: return "Slack"
        case .email: return "Email"
        case .iosMessages: return "Messages"
        case .microsoftTeams: return "Microsoft Teams"
        case .reddit: return "Reddit"
        case .whatsapp: return "WhatsApp"
        case .youtube: return "YouTube"
        case .pinterest: return "Pinterest"
        case .telegram: return "Telegram"
        case .discord: return "Discord"
        case .googleBusiness: return "Google Business"
        case .productListing: return "Product listing"
        }
    }
    
    var iconName: String {
        switch self {
        case .facebook: return "facebook-icon"
        case .instagram: return "instagram-icon"
        case .twitter: return "twitter-icon"
        case .threads: return "threads-icon"
        case .tiktok: return "tiktok-icon"
        case .linkedin: return "linkedin-icon"
        case .slack: return "slack-icon"
        case .email: return "email-icon"
        case .iosMessages: return "messages-icon"
        case .microsoftTeams: return "teams-icon"
        case .reddit: return "reddit-icon"
        case .whatsapp: return "whatsapp-icon"
        case .youtube: return "youtube-icon"
        case .pinterest: return "pinterest-icon"
        case .telegram: return "telegram-icon"
        case .discord: return "discord-icon"
        case .googleBusiness: return "google-icon"
        case .productListing: return "listing-icon"
        }
    }
    
    var primaryColor: Color {
        switch self {
        case .facebook: return Color(red: 0.23, green: 0.35, blue: 0.60)
        case .instagram: return Color(red: 0.83, green: 0.31, blue: 0.55)
        case .twitter: return Color(red: 0.11, green: 0.63, blue: 0.95)
        case .threads: return Color.black
        case .tiktok: return Color(red: 1.0, green: 0.04, blue: 0.29)
        case .linkedin: return Color(red: 0.11, green: 0.42, blue: 0.68)
        case .slack: return Color(red: 0.44, green: 0.06, blue: 0.74)
        case .email: return Color(red: 0.0, green: 0.48, blue: 0.80)
        case .iosMessages: return Color(red: 0.0, green: 0.78, blue: 0.25)
        case .microsoftTeams: return Color(red: 0.38, green: 0.36, blue: 0.80)
        case .reddit: return Color(red: 1.0, green: 0.27, blue: 0.0)
        case .whatsapp: return Color(red: 0.15, green: 0.68, blue: 0.38)
        case .youtube: return Color(red: 1.0, green: 0.0, blue: 0.0)
        case .pinterest: return Color(red: 0.90, green: 0.06, blue: 0.16)
        case .telegram: return Color(red: 0.16, green: 0.63, blue: 0.86)
        case .discord: return Color(red: 0.35, green: 0.40, blue: 0.95)
        case .googleBusiness: return Color(red: 0.26, green: 0.52, blue: 0.96)
        case .productListing: return Color(red: 0.95, green: 0.45, blue: 0.13)
        }
    }
    
    var characterLimit: Int {
        switch self {
        case .facebook: return 63206
        case .instagram: return 2200
        case .twitter: return 280
        case .threads: return 500
        case .tiktok: return 2200
        case .linkedin: return 3000
        case .slack: return 40000
        case .email: return 10000
        case .iosMessages: return 1000
        case .microsoftTeams: return 4000
        case .reddit: return 40000
        case .whatsapp: return 4096
        case .youtube: return 5000
        case .pinterest: return 500
        case .telegram: return 4096
        case .discord: return 2000
        case .googleBusiness: return 1500
        case .productListing: return 4000
        }
    }
    
    var recommendedHashtags: Int {
        switch self {
        case .facebook: return 3
        case .instagram: return 15
        case .twitter: return 2
        case .threads: return 5
        case .tiktok: return 10
        case .linkedin: return 3
        case .slack: return 0
        case .email: return 0
        case .iosMessages: return 0
        case .microsoftTeams: return 0
        case .reddit: return 0
        case .whatsapp: return 0
        case .youtube: return 5
        case .pinterest: return 5
        case .telegram: return 0
        case .discord: return 0
        case .googleBusiness: return 0
        case .productListing: return 0
        }
    }
    
    var tone: String {
        switch self {
        case .facebook: return "casual and engaging"
        case .instagram: return "visual storytelling with emojis"
        case .twitter: return "concise and witty"
        case .threads: return "conversational and interactive"
        case .tiktok: return "trendy and energetic with Gen Z language"
        case .linkedin: return "professional and business-focused"
        case .slack: return "collaborative and team-focused"
        case .email: return "professional and clear"
        case .iosMessages: return "casual and friendly"
        case .microsoftTeams: return "professional and collaborative"
        case .reddit: return "community-driven and discussion-focused"
        case .whatsapp: return "casual and personal messaging"
        case .youtube: return "clear and searchable, written for someone deciding whether to watch"
        case .pinterest: return "descriptive and keyword-rich, aspirational"
        case .telegram: return "direct and conversational"
        case .discord: return "relaxed and community-minded"
        case .googleBusiness: return "warm, local and professional"
        case .productListing: return "concrete and benefit-led, never hypey"
        }
    }
    
    var urlScheme: String {
        switch self {
        case .facebook: return "fb://publish/text"
        case .instagram: return "instagram://camera"
        case .twitter: return "twitter://post"
        case .threads: return "threads://compose"
        case .tiktok: return "tiktok://upload"
        case .linkedin: return "linkedin://compose"
        case .slack: return "slack://open"
        case .email: return "mailto:"
        case .iosMessages: return "sms:"
        case .microsoftTeams: return "msteams://compose"
        case .reddit: return "reddit://"
        case .whatsapp: return "whatsapp://"
        case .youtube: return "youtube://"
        case .pinterest: return "pinterest://"
        case .telegram: return "tg://"
        case .discord: return "discord://"
        case .googleBusiness: return "https://business.google.com"
        case .productListing: return ""
        }
    }
    
    var webURL: String {
        switch self {
        case .facebook: return "https://www.facebook.com"
        case .instagram: return "https://www.instagram.com"
        case .twitter: return "https://twitter.com/compose/tweet"
        case .threads: return "https://www.threads.net"
        case .tiktok: return "https://www.tiktok.com/upload"
        case .linkedin: return "https://www.linkedin.com/feed"
        case .slack: return "https://app.slack.com"
        case .email: return "https://mail.google.com/mail/u/0/#inbox?compose=new"
        case .iosMessages: return "https://messages.apple.com"
        case .microsoftTeams: return "https://teams.microsoft.com"
        case .reddit: return "https://www.reddit.com/submit"
        case .whatsapp: return "https://wa.me"
        case .youtube: return "https://studio.youtube.com"
        case .pinterest: return "https://www.pinterest.com/pin-builder/"
        case .telegram: return "https://web.telegram.org"
        case .discord: return "https://discord.com/app"
        case .googleBusiness: return "https://business.google.com/posts"
        case .productListing: return ""
        }
    }
    
    var description: String {
        switch self {
        case .facebook: return "Personal & engaging posts"
        case .instagram: return "Visual stories & hashtags"
        case .twitter: return "Quick & impactful tweets"
        case .threads: return "Conversational content"
        case .tiktok: return "Trendy & viral content"
        case .linkedin: return "Professional networking"
        case .slack: return "Team collaboration"
        case .email: return "Professional communication"
        case .iosMessages: return "Text messaging"
        case .microsoftTeams: return "Business communication"
        case .reddit: return "Community discussions"
        case .whatsapp: return "Personal messaging"
        case .youtube: return "Titles and descriptions"
        case .pinterest: return "Pin descriptions"
        case .telegram: return "Channels and chats"
        case .discord: return "Community posts"
        case .googleBusiness: return "Posts and review replies"
        case .productListing: return "Etsy, Shopify, Amazon"
        }
    }
}

// CaptionStyle lived here: per-platform tone and instruction strings used to
// build the prompt on the device. Prompt construction moved to the server so
// the endpoint cannot be driven with arbitrary prompts, which left this
// unreferenced. Removed rather than extended with six more dead cases.
// MARK: - Output kind

/// What the user actually wants written.
///
/// The app started as social-captions-only, but the same "talk instead of type"
/// motion is worth more for email — where people lose far more time than they
/// do on an Instagram caption. An email is not a caption with hashtags stripped
/// out: it needs a subject line, a greeting and a sign-off, so it gets its own
/// output kind rather than being squeezed through the caption path.
enum OutputKind: String {
    case caption   // social posts — hashtags, emoji, platform voice
    case message   // chat — short, no hashtags, no sign-off
    case email     // subject line + body
    case video     // YouTube — title + description
    case listing   // product — title + bullets + description

    /// Header for the separate title field, or nil when the output is a single
    /// block of text. A YouTube title and an email subject are the same UI
    /// problem: the most important line, and the one people paste separately.
    var titleLabel: String? {
        switch self {
        case .email:   return "SUBJECT"
        case .video:   return "TITLE"
        case .listing: return "PRODUCT TITLE"
        case .caption, .message: return nil
        }
    }

    var noun: String {
        switch self {
        case .caption: return "caption"
        case .message: return "message"
        case .email:   return "email"
        case .video:   return "description"
        case .listing: return "listing"
        }
    }
}

extension SocialMediaPlatform {
    var outputKind: OutputKind {
        switch self {
        case .email:
            return .email
        case .slack, .microsoftTeams, .iosMessages, .whatsapp:
            return .message
        case .youtube:
            return .video
        case .productListing:
            return .listing
        case .telegram, .discord:
            return .message
        case .facebook, .instagram, .twitter, .threads, .tiktok, .linkedin,
             .reddit, .pinterest, .googleBusiness:
            return .caption
        }
    }

    /// Grouping for the picker. Social first, then the places people write to
    /// actual humans.
    enum Group: String, CaseIterable {
        case social = "SOCIAL POSTS"
        case selling = "SELLING"
        case messages = "MESSAGES"
        case work = "WORK"
    }

    var group: Group {
        switch self {
        case .facebook, .instagram, .twitter, .threads, .tiktok, .reddit, .youtube:
            return .social
        case .productListing, .pinterest, .googleBusiness:
            return .selling
        case .iosMessages, .whatsapp, .telegram, .discord:
            return .messages
        case .email, .slack, .microsoftTeams, .linkedin:
            return .work
        }
    }

    static func platforms(in group: Group) -> [SocialMediaPlatform] {
        allCases.filter { $0.group == group }
    }
}

// MARK: - Tones per output kind

extension CaptionTone {
    /// Tone options that make sense for what's being written. "Hook" is
    /// meaningless on an email; "Formal" is meaningless on TikTok.
    static func options(for kind: OutputKind) -> [CaptionTone] {
        switch kind {
        case .caption:
            return [.auto, .funny, .story, .hook, .inspirational, .professional]
        case .message:
            return [.auto, .funny, .professional, .story]
        case .email:
            return [.auto, .professional, .friendly, .direct, .apologetic]
        case .video:
            return [.auto, .hook, .professional, .story, .funny]
        case .listing:
            return [.auto, .professional, .friendly, .direct]
        }
    }
}
