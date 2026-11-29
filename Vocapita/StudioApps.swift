import StoreKit
import SwiftUI
import UIKit

// "PG App Studios" page (Guide Apps Master/Cross Promotion/cross-promote-apps.md).
// GENERATED for "vtc" by Guide Apps Master/Cross Promotion/studio-apps/generate.py.
// Do not edit by hand: change catalog.json or strings/*.json there and run the generator again.
// Use StudioAppsSection() inside a Settings List/Form, or StudioAppsCard() in a custom layout.
// Never show it during onboarding or on the paywall.

struct StudioApp: Identifiable, Hashable {
    let key: String
    let appID: Int
    let name: String          // current App Store name
    let launched: String      // yyyy-MM-dd, drives the NEW badge
    var id: Int { appID }
    var icon: String { "studio_\(key)" }
    var line: String { StudioApps.t("app_\(key)") }
    var storeURL: URL { URL(string: "https://apps.apple.com/app/id\(appID)")! }
    var isNew: Bool {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        guard let d = f.date(from: launched) else { return false }
        return Date().timeIntervalSince(d) < 45 * 86_400
    }
}

struct StudioSection: Identifiable {
    let titleKey: String
    let apps: [StudioApp]
    var id: String { titleKey }
}

enum StudioApps {
    /// The app's current language. Apps with their own in-app language picker replace this.
    static var languageProvider: () -> String = {
        Bundle.main.preferredLocalizations.first ?? Locale.preferredLanguages.first ?? "en"
    }
    static let accent = Color(studioHex: 0xFF6B54)

    /// Own family first, then games, then the rest (age-filtered by the generator).
    static let sections: [StudioSection] = [
        StudioSection(titleKey: "sec_tools", apps: [
            StudioApp(key: "docyscan", appID: 6740208487, name: "PDF Scanner & OCR: DocyScan", launched: "2025-01-14"),
            StudioApp(key: "megaconvert", appID: 6738279962, name: "Mega Converter: Unit, Currency", launched: "2025-03-20"),
        ]),
        StudioSection(titleKey: "sec_games", apps: [
            StudioApp(key: "brainparkour", appID: 6834763820, name: "Brain Parkour: Mini Games", launched: "2026-11-27"),
            StudioApp(key: "kse", appID: 6804652763, name: "Kids Science Explorer: Games", launched: "2026-09-18"),
            StudioApp(key: "starseekers2", appID: 6759613787, name: "Star Seekers 2: Space Shooter", launched: "2026-03-05"),
            StudioApp(key: "babygames", appID: 6754612338, name: "Baby Games: Toddler Learning", launched: "2025-11-06"),
            StudioApp(key: "soccer", appID: 6753688926, name: "Soccer Legends: Trivia Quiz", launched: "2025-10-07"),
            StudioApp(key: "basketball", appID: 6753718461, name: "Basketball Legends: Trivia", launched: "2025-10-07"),
            StudioApp(key: "starseekers1", appID: 6738390556, name: "Star Seekers: Shard War", launched: "2024-11-26"),
        ]),
        StudioSection(titleKey: "sec_more", apps: [
            StudioApp(key: "plp", appID: 6757080577, name: "Learn European Portuguese Pro", launched: "2026-01-08"),
            StudioApp(key: "lola", appID: 6802579473, name: "Learn Spanish with Lola", launched: "2026-09-10"),
            StudioApp(key: "quest", appID: 6797298776, name: "European Portuguese Quest", launched: "2026-08-19"),
            StudioApp(key: "learnit", appID: 6755307562, name: "Portugal Lifestyle: Learn it", launched: "2025-11-24"),
            StudioApp(key: "expats", appID: 6797305678, name: "Expats In Portugal: Portuguese", launched: "2026-08-12"),
            StudioApp(key: "babygrowth", appID: 6813825643, name: "Baby Growth Tracker Pro", launched: "2026-09-28"),
            StudioApp(key: "bible", appID: 6753075938, name: "Bible Quiz & Daily Verse", launched: "2025-10-03"),
            StudioApp(key: "cyclebuddy", appID: 6762289803, name: "Cyclebuddy: Group Bike Rides", launched: "2026-05-07"),
            StudioApp(key: "dinkup", appID: 6760656546, name: "Pickleball Near Me: DinkUp", launched: "2026-03-25"),
            StudioApp(key: "tidehook", appID: 6809577914, name: "TideHook: Fishing Tides", launched: "2026-10-02"),
            StudioApp(key: "aftermath", appID: 6796052485, name: "Aftermath: Breakup & Grief", launched: "2026-08-22"),
        ]),
    ]
    static var all: [StudioApp] { sections.flatMap(\.apps) }
    /// Newest app on the page, shown on the Settings card.
    static var featured: StudioApp { all.max { $0.launched < $1.launched } ?? all[0] }

    static func t(_ key: String) -> String {
        let table = strings[resolvedLanguage] ?? strings["en"]!
        return table[key] ?? strings["en"]?[key] ?? key
    }

    static var resolvedLanguage: String {
        let raw = languageProvider().replacingOccurrences(of: "_", with: "-")
        if strings[raw] != nil { return raw }
        let parts = raw.split(separator: "-").map(String.init)
        let base = parts.first?.lowercased() ?? "en"
        switch base {
        case "pt":
            let br = parts.contains("BR")
            if br, strings["pt-BR"] != nil { return "pt-BR" }
            return strings["pt-PT"] != nil ? "pt-PT" : (strings["pt-BR"] != nil ? "pt-BR" : "en")
        case "zh":
            let hant = parts.contains("Hant") || parts.contains("TW") || parts.contains("HK") || parts.contains("MO")
            if hant, strings["zh-Hant"] != nil { return "zh-Hant" }
            return strings["zh-Hans"] != nil ? "zh-Hans" : (strings["zh-Hant"] != nil ? "zh-Hant" : "en")
        case "no", "nn": return strings["nb"] != nil ? "nb" : "en"
        case "tl": return strings["fil"] != nil ? "fil" : "en"
        default: return strings[base] != nil ? base : "en"
        }
    }

    static let strings: [String: [String: String]] = [
        "en": ["app_aftermath": "Gentle support after a breakup or a loss", "app_babygames": "Gentle learning games for ages 1 to 4", "app_babygrowth": "Track a baby's growth, sleep and feeds", "app_basketball": "Basketball trivia about the stars of the game", "app_bible": "Bible quizzes and a verse every day", "app_brainparkour": "15 quick brain games for every day", "app_cyclebuddy": "Bike routes and group rides", "app_dinkup": "Find pickleball courts and players", "app_docyscan": "Scan documents to clean PDFs", "app_expats": "Portuguese for people settling in Portugal", "app_kse": "Science games for curious kids", "app_learnit": "Lessons and real conversations in Portuguese", "app_lola": "Learn Spanish with a friendly guide", "app_megaconvert": "Convert units and currencies in a tap", "app_plp": "Learn the Portuguese spoken in Portugal", "app_quest": "A daily Portuguese word game", "app_soccer": "Football trivia about the greatest players", "app_starseekers1": "A space adventure across the stars", "app_starseekers2": "Fly your ship through new star systems", "app_tidehook": "Tide times for fishing days, offline", "done": "Done", "get": "GET", "hint": "Opens the App Store", "new": "NEW", "sec_games": "Games", "sec_more": "More apps", "sec_tools": "Everyday tools", "see_all": "See all %1 apps", "studio": "A small studio making apps and games for everyday life.", "title": "More apps from PG App Studios"],
    ]
}

// MARK: - App Store inside the app

@MainActor
enum StudioStoreSheet {
    private final class Delegate: NSObject, SKStoreProductViewControllerDelegate {
        func productViewControllerDidFinish(_ vc: SKStoreProductViewController) { vc.dismiss(animated: true) }
    }
    private static let delegate = Delegate()

    static func open(_ app: StudioApp) {
        guard let top = topViewController() else { UIApplication.shared.open(app.storeURL); return }
        let vc = SKStoreProductViewController()
        vc.delegate = delegate
        top.present(vc, animated: true)
        vc.loadProduct(withParameters: [SKStoreProductParameterITunesItemIdentifier: NSNumber(value: app.appID)]) { ok, _ in
            guard !ok else { return }
            DispatchQueue.main.async { vc.dismiss(animated: true) { UIApplication.shared.open(app.storeURL) } }
        }
    }

    private static func topViewController() -> UIViewController? {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        var top = (windows.first(where: \.isKeyWindow) ?? windows.first)?.rootViewController
        while let next = top?.presentedViewController { top = next }
        return top
    }
}

// MARK: - Settings entry points

/// For a Settings `List`/`Form`: the newest app, then an icon strip with "See all N apps".
struct StudioAppsSection: View {
    /// true = push inside the current NavigationStack; false = open as a sheet.
    var push = true
    @State private var showPage = false

    var body: some View {
        Section {
            Button { StudioStoreSheet.open(StudioApps.featured) } label: {
                StudioAppRow(app: StudioApps.featured, style: .plain)
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text(StudioApps.t("hint")))
            if push {
                NavigationLink { StudioAppsPage() } label: { StudioIconStrip() }
            } else {
                Button { showPage = true } label: { StudioIconStrip(chevron: true) }
                    .buttonStyle(.plain)
                    .sheet(isPresented: $showPage) { StudioAppsPage.inSheet() }
            }
        } header: {
            Text(StudioApps.t("title"))
        }
    }
}

/// For custom Settings layouts (cards, not a List): same content in a plain VStack.
/// Wrap it in the app's own card container.
struct StudioAppsCard: View {
    var push = true
    var titleFont: Font = .system(.headline, design: .rounded).weight(.bold)
    @State private var showPage = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(StudioApps.t("title")).font(titleFont)
                .fixedSize(horizontal: false, vertical: true)
            Button { StudioStoreSheet.open(StudioApps.featured) } label: {
                StudioAppRow(app: StudioApps.featured, style: .plain)
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text(StudioApps.t("hint")))
            if push {
                NavigationLink { StudioAppsPage() } label: { StudioIconStrip(chevron: true) }
                    .buttonStyle(.plain)
            } else {
                Button { showPage = true } label: { StudioIconStrip(chevron: true) }
                    .buttonStyle(.plain)
                    .sheet(isPresented: $showPage) { StudioAppsPage.inSheet() }
            }
        }
    }
}

struct StudioIconStrip: View {
    var chevron = false
    var body: some View {
        HStack(spacing: 6) {
            HStack(spacing: -10) {
                ForEach(Array(StudioApps.all.prefix(6))) { app in
                    Image(app.icon).resizable().scaledToFill()
                        .frame(width: 36, height: 36)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .stroke(Color(uiColor: .systemBackground), lineWidth: 2))
                        .accessibilityHidden(true)
                }
            }
            Spacer(minLength: 8)
            Text(StudioApps.t("see_all").replacingOccurrences(of: "%1", with: "\(StudioApps.all.count)"))
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(StudioApps.accent)
                .lineLimit(1).minimumScaleFactor(0.7)
            if chevron {
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .bold))
                    .foregroundStyle(StudioApps.accent)
            }
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }
}

// MARK: - Full page

struct StudioAppsPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                hero
                ForEach(StudioApps.sections) { section in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(StudioApps.t(section.titleKey))
                            .font(.system(.title3, design: .rounded).weight(.bold))
                            .foregroundStyle(Color(studioHex: 0xFDE68A))
                            .accessibilityAddTraits(.isHeader)
                        VStack(spacing: 10) {
                            ForEach(section.apps) { app in
                                Button { StudioStoreSheet.open(app) } label: {
                                    StudioAppRow(app: app, style: .dark)
                                        .padding(12)
                                        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.10), lineWidth: 1))
                                }
                                .buttonStyle(StudioPressStyle())
                                .accessibilityHint(Text(StudioApps.t("hint")))
                            }
                        }
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 120)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .background(background.ignoresSafeArea())
        .navigationTitle("PG App Studios")
        .navigationBarTitleDisplayMode(.inline)
        .modifier(StudioDarkBar())
        .environment(\.colorScheme, .dark)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("PG App Studios")
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
            Text(StudioApps.t("studio"))
                .font(.system(.callout, design: .rounded))
                .foregroundStyle(.white.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 6)
    }

    private var hero: some View {
        let app = StudioApps.featured
        return Button { StudioStoreSheet.open(app) } label: {
            HStack(spacing: 14) {
                Image(app.icon).resizable().scaledToFill()
                    .frame(width: 84, height: 84)
                    .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                    .shadow(color: .black.opacity(0.35), radius: 10, y: 5)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    if app.isNew { StudioNewBadge() }
                    Text(app.name)
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(app.line)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.white.opacity(0.75))
                        .fixedSize(horizontal: false, vertical: true)
                    StudioGetPill(onDark: true).padding(.top, 2)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .background(
                LinearGradient(colors: [StudioApps.accent.opacity(0.55), .white.opacity(0.06)],
                               startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.18), lineWidth: 1))
        }
        .buttonStyle(StudioPressStyle())
        .accessibilityHint(Text(StudioApps.t("hint")))
    }

    private var background: some View {
        ZStack {
            LinearGradient(colors: [Color(studioHex: 0x0B1026), Color(studioHex: 0x161B3D)],
                           startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [StudioApps.accent.opacity(0.45), .clear],
                           center: .topTrailing, startRadius: 10, endRadius: 420)
        }
    }

    /// The page wrapped for a sheet, with its own navigation bar and Done button.
    static func inSheet() -> some View { StudioSheetWrapper() }
}

private struct StudioSheetWrapper: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationView {
            StudioAppsPage()
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(StudioApps.t("done")) { dismiss() }.foregroundStyle(.white)
                    }
                }
        }
        .navigationViewStyle(.stack)
    }
}

struct StudioAppRow: View {
    enum Style { case plain, dark }
    let app: StudioApp
    var style: Style = .plain

    var body: some View {
        HStack(spacing: 12) {
            Image(app.icon).resizable().scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(.black.opacity(0.06), lineWidth: 0.5))
                .shadow(color: .black.opacity(style == .dark ? 0.3 : 0.12), radius: 4, y: 2)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(app.name)
                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                        .foregroundStyle(style == .dark ? Color.white : Color.primary)
                        .fixedSize(horizontal: false, vertical: true)
                    if app.isNew { StudioNewBadge() }
                }
                Text(app.line)
                    .font(.system(.footnote, design: .rounded))
                    .foregroundStyle(style == .dark ? Color.white.opacity(0.7) : Color.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            StudioGetPill(onDark: style == .dark)
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct StudioGetPill: View {
    var onDark = false
    var body: some View {
        Text(StudioApps.t("get"))
            .font(.system(.footnote, design: .rounded).weight(.heavy))
            .lineLimit(1).minimumScaleFactor(0.7)
            .padding(.horizontal, 14).padding(.vertical, 6)
            .background(Capsule().fill(onDark ? Color.white : StudioApps.accent.opacity(0.14)))
            .foregroundStyle(onDark ? Color(studioHex: 0x0B1026) : StudioApps.accent)
    }
}

struct StudioNewBadge: View {
    var body: some View {
        Text(StudioApps.t("new"))
            .font(.system(size: 10, weight: .heavy, design: .rounded))
            .lineLimit(1).minimumScaleFactor(0.7)
            .foregroundStyle(.white)
            .padding(.horizontal, 7).padding(.vertical, 2)
            .background(Capsule().fill(Color(studioHex: 0xE11D48)))
    }
}

private struct StudioPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

private struct StudioDarkBar: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content
                .toolbarBackground(Color(studioHex: 0x0B1026), for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbarColorScheme(.dark, for: .navigationBar)
        } else {
            content
        }
    }
}

extension Color {
    init(studioHex hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}
