import Foundation

/// The language the finished post is written in.
///
/// Deliberately independent of what the user speaks. Someone in Lisbon talking
/// in Portuguese may well want the caption in English because that is where
/// their audience is — that is a normal case for this app, not an edge case.
enum OutputLanguage: String, CaseIterable, Identifiable, Codable {
    case auto

    case english, spanish, portuguesePT, portugueseBR, french, german, italian
    case dutch, polish, swedish, norwegian, danish, finnish, greek, czech
    case romanian, hungarian, ukrainian, russian, turkish, arabic, hebrew
    case hindi, bengali, urdu, punjabi, marathi, tamil, telugu
    case indonesian, malay, vietnamese, thai, filipino, persian, swahili
    case japanese, korean, chineseSimplified, chineseTraditional

    var id: String { rawValue }

    /// Shown in the picker, in the language itself — someone looking for their
    /// own language scans for their own word for it, not the English one.
    var nativeName: String {
        switch self {
        case .auto:                return "Same as I speak"
        case .english:             return "English"
        case .spanish:             return "Español"
        case .portuguesePT:        return "Português (Portugal)"
        case .portugueseBR:        return "Português (Brasil)"
        case .french:              return "Français"
        case .german:              return "Deutsch"
        case .italian:             return "Italiano"
        case .dutch:               return "Nederlands"
        case .polish:              return "Polski"
        case .swedish:             return "Svenska"
        case .norwegian:           return "Norsk"
        case .danish:              return "Dansk"
        case .finnish:             return "Suomi"
        case .greek:               return "Ελληνικά"
        case .czech:               return "Čeština"
        case .romanian:            return "Română"
        case .hungarian:           return "Magyar"
        case .ukrainian:           return "Українська"
        case .russian:             return "Русский"
        case .turkish:             return "Türkçe"
        case .arabic:              return "العربية"
        case .hebrew:              return "עברית"
        case .hindi:               return "हिन्दी"
        case .bengali:             return "বাংলা"
        case .urdu:                return "اردو"
        case .punjabi:             return "ਪੰਜਾਬੀ"
        case .marathi:             return "मराठी"
        case .tamil:               return "தமிழ்"
        case .telugu:              return "తెలుగు"
        case .persian:             return "فارسی"
        case .swahili:             return "Kiswahili"
        case .indonesian:          return "Bahasa Indonesia"
        case .malay:               return "Bahasa Melayu"
        case .vietnamese:          return "Tiếng Việt"
        case .thai:                return "ไทย"
        case .filipino:            return "Filipino"
        case .japanese:            return "日本語"
        case .korean:              return "한국어"
        case .chineseSimplified:   return "简体中文"
        case .chineseTraditional:  return "繁體中文"
        }
    }

    var flag: String {
        switch self {
        case .auto:                return "🎙️"
        case .english:             return "🇬🇧"
        case .spanish:             return "🇪🇸"
        case .portuguesePT:        return "🇵🇹"
        case .portugueseBR:        return "🇧🇷"
        case .french:              return "🇫🇷"
        case .german:              return "🇩🇪"
        case .italian:             return "🇮🇹"
        case .dutch:               return "🇳🇱"
        case .polish:              return "🇵🇱"
        case .swedish:             return "🇸🇪"
        case .norwegian:           return "🇳🇴"
        case .danish:              return "🇩🇰"
        case .finnish:             return "🇫🇮"
        case .greek:               return "🇬🇷"
        case .czech:               return "🇨🇿"
        case .romanian:            return "🇷🇴"
        case .hungarian:           return "🇭🇺"
        case .ukrainian:           return "🇺🇦"
        case .russian:             return "🇷🇺"
        case .turkish:             return "🇹🇷"
        case .arabic:              return "🇸🇦"
        case .hebrew:              return "🇮🇱"
        case .hindi:               return "🇮🇳"
        case .bengali:             return "🇧🇩"
        case .urdu:                return "🇵🇰"
        case .punjabi:             return "🇮🇳"
        case .marathi:             return "🇮🇳"
        case .tamil:               return "🇮🇳"
        case .telugu:              return "🇮🇳"
        case .persian:             return "🇮🇷"
        case .swahili:             return "🇰🇪"
        case .indonesian:          return "🇮🇩"
        case .malay:               return "🇲🇾"
        case .vietnamese:          return "🇻🇳"
        case .thai:                return "🇹🇭"
        case .filipino:            return "🇵🇭"
        case .japanese:            return "🇯🇵"
        case .korean:              return "🇰🇷"
        case .chineseSimplified:   return "🇨🇳"
        case .chineseTraditional:  return "🇹🇼"
        }
    }

    /// What gets sent to the backend. The server names this language in the
    /// prompt, which is safe because it is a deliberate target rather than an
    /// illustrative example.
    var promptName: String {
        switch self {
        case .auto:                return "auto"
        case .english:             return "English"
        case .spanish:             return "Spanish"
        case .portuguesePT:        return "European Portuguese (as spoken in Portugal)"
        case .portugueseBR:        return "Brazilian Portuguese"
        case .french:              return "French"
        case .german:              return "German"
        case .italian:             return "Italian"
        case .dutch:               return "Dutch"
        case .polish:              return "Polish"
        case .swedish:             return "Swedish"
        case .norwegian:           return "Norwegian"
        case .danish:              return "Danish"
        case .finnish:             return "Finnish"
        case .greek:               return "Greek"
        case .czech:               return "Czech"
        case .romanian:            return "Romanian"
        case .hungarian:           return "Hungarian"
        case .ukrainian:           return "Ukrainian"
        case .russian:             return "Russian"
        case .turkish:             return "Turkish"
        case .arabic:              return "Arabic"
        case .hebrew:              return "Hebrew"
        case .hindi:               return "Hindi"
        case .bengali:             return "Bengali"
        case .urdu:                return "Urdu"
        case .punjabi:             return "Punjabi"
        case .marathi:             return "Marathi"
        case .tamil:               return "Tamil"
        case .telugu:              return "Telugu"
        case .persian:             return "Persian (Farsi)"
        case .swahili:             return "Swahili"
        case .indonesian:          return "Indonesian"
        case .malay:               return "Malay"
        case .vietnamese:          return "Vietnamese"
        case .thai:                return "Thai"
        case .filipino:            return "Filipino"
        case .japanese:            return "Japanese"
        case .korean:              return "Korean"
        case .chineseSimplified:   return "Simplified Chinese"
        case .chineseTraditional:  return "Traditional Chinese"
        }
    }

    /// Short label for the chip on the result screen.
    var shortLabel: String {
        switch self {
        case .auto:               return "Auto"
        case .portuguesePT:       return "Português"
        case .portugueseBR:       return "Português BR"
        case .chineseSimplified:  return "中文"
        case .chineseTraditional: return "繁體"
        case .english:            return "English"
        case .hindi:              return "हिन्दी"
        case .arabic:             return "العربية"
        case .japanese:           return "日本語"
        default:                  return nativeName
        }
    }

    /// Offered first, before the full list. Ordered roughly by number of
    /// speakers worldwide, with both Portuguese variants kept near the top
    /// because they are this app's home market.
    static let popular: [OutputLanguage] = [
        .auto,
        .english, .chineseSimplified, .hindi, .spanish, .arabic,
        .french, .portuguesePT, .portugueseBR, .russian,
        .japanese, .german, .indonesian, .italian
    ]

    static var others: [OutputLanguage] {
        allCases.filter { !popular.contains($0) }
    }

    /// Best guess from the phone's own settings, used the first time only.
    static var deviceDefault: OutputLanguage {
        guard let code = Locale.current.language.languageCode?.identifier else { return .auto }
        let region = Locale.current.region?.identifier

        switch code {
        case "en": return .english
        case "es": return .spanish
        case "pt": return region == "BR" ? .portugueseBR : .portuguesePT
        case "fr": return .french
        case "de": return .german
        case "it": return .italian
        case "nl": return .dutch
        default:   return .auto
        }
    }
}
