import SwiftUI

// MARK: - Colors

/// The app's palette.
///
/// v1.0 painted a saturated purple gradient behind every screen, which made text
/// hard to read, dated the app, and fought with the platform brand colours on the
/// picker. This palette is warm and high-contrast instead: cream paper in light
/// mode, deep plum in dark, with a friendly coral doing the work everywhere.
enum AppColor {

    // Brand
    static let coral      = dynamic(light: 0xFF6B54, dark: 0xFF7D68)
    static let sunny      = dynamic(light: 0xFFB020, dark: 0xFFC24D)
    static let mint       = dynamic(light: 0x18B98A, dark: 0x3FD6A6)
    static let sky        = dynamic(light: 0x3E8CFF, dark: 0x6BA6FF)

    // Surfaces
    static let background = dynamic(light: 0xFFF9F4, dark: 0x14111C)
    static let surface    = dynamic(light: 0xFFFFFF, dark: 0x201C2B)
    static let surfaceAlt = dynamic(light: 0xFFF1E8, dark: 0x2A2537)

    // Text
    static let ink        = dynamic(light: 0x1F1A2E, dark: 0xF7F4FF)
    static let inkSoft    = dynamic(light: 0x6B6480, dark: 0xA79FBD)
    static let inkFaint   = dynamic(light: 0x9C94AD, dark: 0x746C89)

    // Lines
    static let hairline   = dynamic(light: 0xEDE3DA, dark: 0x342E45)

    /// Warm hero gradient — used sparingly, on one element per screen.
    static var heroGradient: LinearGradient {
        LinearGradient(colors: [coral, sunny],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    /// Resolves per trait collection, so a single definition serves light and
    /// dark and respects the user's in-app theme override.
    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red:   CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue:  CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

// MARK: - Type

/// Everything is SF Rounded. It reads as friendly rather than corporate, which
/// suits an audience that just wants a caption without learning a tool.
enum AppFont {
    static func display(_ size: CGFloat = 32) -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static func title(_ size: CGFloat = 22)   -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static func headline(_ size: CGFloat = 17)-> Font { .system(size: size, weight: .semibold, design: .rounded) }
    static func body(_ size: CGFloat = 16)    -> Font { .system(size: size, weight: .regular, design: .rounded) }
    static func label(_ size: CGFloat = 14)   -> Font { .system(size: size, weight: .medium, design: .rounded) }
    static func caption(_ size: CGFloat = 12) -> Font { .system(size: size, weight: .medium, design: .rounded) }
}

// MARK: - Metrics

enum Metric {
    static let gutter: CGFloat = 20
    static let cardRadius: CGFloat = 20
    static let buttonRadius: CGFloat = 18
    static let buttonHeight: CGFloat = 56
}

// MARK: - Components

/// The one big friendly button. Full width, generous tap target, gradient fill.
struct PrimaryButton: View {
    let title: String
    var icon: String?
    var isLoading: Bool = false
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button {
            guard isEnabled, !isLoading else { return }
            HapticManager.shared.buttonTap()
            action()
        } label: {
            ZStack {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    HStack(spacing: 9) {
                        if let icon {
                            Image(systemName: icon).font(.system(size: 16, weight: .bold))
                        }
                        Text(title).font(AppFont.headline(17))
                    }
                    .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: Metric.buttonHeight)
            .background(AppColor.heroGradient, in: RoundedRectangle(cornerRadius: Metric.buttonRadius))
            .shadow(color: AppColor.coral.opacity(0.35), radius: 14, y: 6)
            .opacity(isEnabled ? 1 : 0.45)
        }
        .buttonStyle(BouncyButtonStyle())
        .disabled(!isEnabled || isLoading)
    }
}

/// Quieter secondary action.
struct SecondaryButton: View {
    let title: String
    var icon: String?
    let action: () -> Void

    var body: some View {
        Button {
            HapticManager.shared.lightImpact()
            action()
        } label: {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon).font(.system(size: 15, weight: .semibold))
                }
                Text(title).font(AppFont.headline(16))
            }
            .foregroundStyle(AppColor.ink)
            .frame(maxWidth: .infinity)
            .frame(height: Metric.buttonHeight)
            .background(AppColor.surfaceAlt, in: RoundedRectangle(cornerRadius: Metric.buttonRadius))
        }
        .buttonStyle(BouncyButtonStyle())
    }
}

/// Standard content card.
struct Card<Content: View>: View {
    var padding: CGFloat = 18
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Metric.cardRadius))
            .overlay(
                RoundedRectangle(cornerRadius: Metric.cardRadius)
                    .stroke(AppColor.hairline, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.05), radius: 12, y: 4)
    }
}

/// Small rounded tag used for tone and topic choices.
struct ChoiceChip: View {
    let title: String
    var icon: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            HapticManager.shared.lightImpact()
            action()
        } label: {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon).font(.system(size: 13, weight: .semibold))
                }
                Text(title).font(AppFont.label(15))
            }
            .foregroundStyle(isSelected ? .white : AppColor.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .background {
                if isSelected {
                    Capsule().fill(AppColor.heroGradient)
                } else {
                    Capsule().fill(AppColor.surface)
                        .overlay(Capsule().stroke(AppColor.hairline, lineWidth: 1.5))
                }
            }
        }
        .buttonStyle(BouncyButtonStyle())
    }
}

/// Presses feel springy rather than dead. Cheap, and it makes the app feel alive.
struct BouncyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Layout helper

/// Wraps chips onto as many lines as they need.
struct FlowLayout: Layout {
    var spacing: CGFloat = 10

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, lineHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += lineHeight + spacing
                lineHeight = 0
            }
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
        return CGSize(width: maxWidth, height: y + lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, lineHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += lineHeight + spacing
                lineHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}

// MARK: - Brand mark

/// The app icon, drawn rather than shipped as an image.
///
/// Uses the same 512-unit geometry as `logo-design/make_icon.py`, so the icon
/// on the home screen and the mark inside the app cannot drift apart. It also
/// means the mark recolours with the palette instead of being baked into a PNG
/// — the old `VocapitaLogo` asset was still purple long after the app wasn't.
struct BrandMark: View {
    // Decorative — announcing "Voice to Caption logo" on every screen is noise
    // for a VoiceOver user, not information.
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.225)
                .fill(AppColor.heroGradient)

            // Filled even-odd, so the waveform bars punch back through to the
            // gradient rather than being drawn on top of it.
            BubbleWaveShape()
                .fill(AppColor.background, style: FillStyle(eoFill: true))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

private struct BubbleWaveShape: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 512
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * s, y: y * s) }

        var path = Path()

        path.addRoundedRect(in: CGRect(x: 96 * s, y: 112 * s, width: 320 * s, height: 256 * s),
                            cornerSize: CGSize(width: 72 * s, height: 72 * s))

        path.move(to: p(196, 336))
        path.addLine(to: p(182, 418))
        path.addQuadCurve(to: p(194, 423), control: p(180, 430))
        path.addLine(to: p(278, 354))
        path.closeSubpath()

        for (x, y, h) in [(169.0, 216.0, 48.0), (207.0, 194.0, 92.0), (245.0, 174.0, 132.0),
                          (283.0, 194.0, 92.0), (321.0, 216.0, 48.0)] {
            path.addRoundedRect(in: CGRect(x: x * s, y: y * s, width: 22 * s, height: h * s),
                                cornerSize: CGSize(width: 11 * s, height: 11 * s))
        }

        return path
    }
}
