import SwiftUI

// MARK: - Professional Social Media Logo Shapes

struct FacebookLogoShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // More accurate Facebook "f" logo shape
        let strokeWidth = width * 0.12
        
        // Vertical stem
        path.addRoundedRect(
            in: CGRect(x: width * 0.42, y: height * 0.15, width: strokeWidth, height: height * 0.7),
            cornerSize: CGSize(width: strokeWidth * 0.2, height: strokeWidth * 0.2)
        )
        
        // Top horizontal bar
        path.addRoundedRect(
            in: CGRect(x: width * 0.42, y: height * 0.15, width: width * 0.35, height: strokeWidth),
            cornerSize: CGSize(width: strokeWidth * 0.3, height: strokeWidth * 0.3)
        )
        
        // Middle horizontal bar (shorter)
        path.addRoundedRect(
            in: CGRect(x: width * 0.42, y: height * 0.42, width: width * 0.25, height: strokeWidth * 0.8),
            cornerSize: CGSize(width: strokeWidth * 0.3, height: strokeWidth * 0.3)
        )
        
        return path
    }
}

struct InstagramLogoShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // Outer rounded square with more accurate proportions
        let outerRect = CGRect(x: width * 0.15, y: height * 0.15, width: width * 0.7, height: height * 0.7)
        path.addRoundedRect(in: outerRect, cornerSize: CGSize(width: width * 0.12, height: width * 0.12))
        
        // Inner circle (camera lens) - more accurate size
        let centerX = width * 0.5
        let centerY = height * 0.5
        let radius = width * 0.12
        path.addEllipse(in: CGRect(x: centerX - radius, y: centerY - radius, width: radius * 2, height: radius * 2))
        
        // Flash dot - better positioned
        let flashRadius = width * 0.035
        let flashX = width * 0.68
        let flashY = height * 0.32
        path.addEllipse(in: CGRect(x: flashX - flashRadius, y: flashY - flashRadius, width: flashRadius * 2, height: flashRadius * 2))
        
        return path
    }
}

struct TwitterLogoShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // Modern Twitter X logo
        let strokeWidth = width * 0.08
        let centerX = width * 0.5
        let centerY = height * 0.5
        let size = width * 0.35
        
        // First diagonal line (top-left to bottom-right)
        path.move(to: CGPoint(x: centerX - size, y: centerY - size))
        path.addLine(to: CGPoint(x: centerX + size, y: centerY + size))
        
        // Second diagonal line (top-right to bottom-left)
        path.move(to: CGPoint(x: centerX + size, y: centerY - size))
        path.addLine(to: CGPoint(x: centerX - size, y: centerY + size))
        
        return path.strokedPath(StrokeStyle(lineWidth: strokeWidth, lineCap: .round))
    }
}

struct LinkedInLogoShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // "in" letters
        // Letter "i"
        let iWidth = width * 0.15
        let iX = width * 0.25
        
        // Dot of "i"
        path.addEllipse(in: CGRect(x: iX, y: height * 0.15, width: iWidth, height: iWidth))
        
        // Stem of "i"
        path.addRect(CGRect(x: iX, y: height * 0.4, width: iWidth, height: height * 0.45))
        
        // Letter "n"
        let nX = width * 0.55
        let nWidth = width * 0.15
        
        // Left stem of "n"
        path.addRect(CGRect(x: nX, y: height * 0.4, width: nWidth, height: height * 0.45))
        
        // Right stem of "n"
        path.addRect(CGRect(x: nX + width * 0.25, y: height * 0.4, width: nWidth, height: height * 0.45))
        
        // Top bar of "n"
        path.addRect(CGRect(x: nX, y: height * 0.4, width: width * 0.4, height: nWidth))
        
        return path
    }
}

struct TikTokLogoShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // TikTok's distinctive "d" shape - more accurate
        let centerX = width * 0.45
        let centerY = height * 0.5
        
        // Main body circle
        let bodyRadius = width * 0.15
        path.addEllipse(in: CGRect(
            x: centerX - bodyRadius,
            y: centerY + height * 0.1 - bodyRadius,
            width: bodyRadius * 2,
            height: bodyRadius * 2
        ))
        
        // Vertical stem
        let stemWidth = width * 0.1
        path.addRect(CGRect(
            x: centerX + bodyRadius - stemWidth/2,
            y: height * 0.2,
            width: stemWidth,
            height: height * 0.6
        ))
        
        // Top curve (TikTok's signature curve)
        let curveStart = CGPoint(x: centerX + bodyRadius, y: height * 0.2)
        path.move(to: curveStart)
        
        // Create the characteristic curved top
        path.addCurve(
            to: CGPoint(x: width * 0.75, y: height * 0.25),
            control1: CGPoint(x: width * 0.6, y: height * 0.15),
            control2: CGPoint(x: width * 0.7, y: height * 0.2)
        )
        
        path.addCurve(
            to: CGPoint(x: width * 0.7, y: height * 0.35),
            control1: CGPoint(x: width * 0.8, y: height * 0.3),
            control2: CGPoint(x: width * 0.75, y: height * 0.35)
        )
        
        path.addCurve(
            to: CGPoint(x: centerX + bodyRadius - stemWidth, y: height * 0.3),
            control1: CGPoint(x: width * 0.65, y: height * 0.35),
            control2: CGPoint(x: width * 0.55, y: height * 0.32)
        )
        
        return path
    }
}

struct RedditLogoShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // Reddit's Snoo mascot head shape
        let centerX = width * 0.5
        let centerY = height * 0.45
        
        // Main head (circle)
        let headRadius = width * 0.25
        path.addEllipse(in: CGRect(
            x: centerX - headRadius,
            y: centerY - headRadius,
            width: headRadius * 2,
            height: headRadius * 2
        ))
        
        // Left antenna
        let antennaRadius = width * 0.05
        path.addEllipse(in: CGRect(
            x: centerX - headRadius * 0.6 - antennaRadius,
            y: centerY - headRadius * 1.3 - antennaRadius,
            width: antennaRadius * 2,
            height: antennaRadius * 2
        ))
        
        // Right antenna  
        path.addEllipse(in: CGRect(
            x: centerX + headRadius * 0.6 - antennaRadius,
            y: centerY - headRadius * 1.3 - antennaRadius,
            width: antennaRadius * 2,
            height: antennaRadius * 2
        ))
        
        // Antenna lines
        path.move(to: CGPoint(x: centerX - headRadius * 0.6, y: centerY - headRadius * 1.3))
        path.addLine(to: CGPoint(x: centerX - headRadius * 0.3, y: centerY - headRadius * 0.8))
        
        path.move(to: CGPoint(x: centerX + headRadius * 0.6, y: centerY - headRadius * 1.3))
        path.addLine(to: CGPoint(x: centerX + headRadius * 0.3, y: centerY - headRadius * 0.8))
        
        // Eyes (two dots)
        let eyeRadius = width * 0.03
        path.addEllipse(in: CGRect(
            x: centerX - headRadius * 0.4 - eyeRadius,
            y: centerY - eyeRadius,
            width: eyeRadius * 2,
            height: eyeRadius * 2
        ))
        
        path.addEllipse(in: CGRect(
            x: centerX + headRadius * 0.4 - eyeRadius,
            y: centerY - eyeRadius,
            width: eyeRadius * 2,
            height: eyeRadius * 2
        ))
        
        // Mouth (small curve)
        path.addArc(center: CGPoint(x: centerX, y: centerY + headRadius * 0.3),
                   radius: headRadius * 0.2,
                   startAngle: .degrees(0),
                   endAngle: .degrees(180),
                   clockwise: false)
        
        return path
    }
}

struct SlackIconShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // Create Slack's hashtag-like shape with rounded corners
        let thickness = width * 0.15
        let _ = width * 0.25 // spacing for potential future use
        
        // Horizontal bars
        path.addRoundedRect(
            in: CGRect(x: 0, y: height * 0.3, width: width, height: thickness),
            cornerSize: CGSize(width: thickness/2, height: thickness/2)
        )
        path.addRoundedRect(
            in: CGRect(x: 0, y: height * 0.55, width: width, height: thickness),
            cornerSize: CGSize(width: thickness/2, height: thickness/2)
        )
        
        // Vertical bars
        path.addRoundedRect(
            in: CGRect(x: width * 0.3, y: 0, width: thickness, height: height),
            cornerSize: CGSize(width: thickness/2, height: thickness/2)
        )
        path.addRoundedRect(
            in: CGRect(x: width * 0.55, y: 0, width: thickness, height: height),
            cornerSize: CGSize(width: thickness/2, height: thickness/2)
        )
        
        return path
    }
}

struct EmailIconShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // Envelope body
        path.addRoundedRect(
            in: CGRect(x: 0, y: height * 0.2, width: width, height: height * 0.6),
            cornerSize: CGSize(width: height * 0.05, height: height * 0.05)
        )
        
        // Envelope flap
        path.move(to: CGPoint(x: 0, y: height * 0.2))
        path.addLine(to: CGPoint(x: width * 0.5, y: height * 0.6))
        path.addLine(to: CGPoint(x: width, y: height * 0.2))
        
        return path
    }
}

struct MessagesIconShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // Speech bubble with tail
        let bubbleHeight = height * 0.75
        let bubbleWidth = width * 0.9
        let cornerRadius = bubbleHeight * 0.2
        
        // Main bubble
        path.addRoundedRect(
            in: CGRect(x: width * 0.05, y: 0, width: bubbleWidth, height: bubbleHeight),
            cornerSize: CGSize(width: cornerRadius, height: cornerRadius)
        )
        
        // Tail
        path.move(to: CGPoint(x: width * 0.2, y: bubbleHeight))
        path.addLine(to: CGPoint(x: width * 0.1, y: height))
        path.addLine(to: CGPoint(x: width * 0.35, y: bubbleHeight))
        path.closeSubpath()
        
        return path
    }
}

struct TeamsIconShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // Microsoft Teams "T" shape
        let strokeWidth = width * 0.15
        
        // Horizontal bar of T
        path.addRoundedRect(
            in: CGRect(x: 0, y: height * 0.1, width: width, height: strokeWidth),
            cornerSize: CGSize(width: strokeWidth/2, height: strokeWidth/2)
        )
        
        // Vertical bar of T
        path.addRoundedRect(
            in: CGRect(x: width * 0.425, y: height * 0.1, width: strokeWidth, height: height * 0.8),
            cornerSize: CGSize(width: strokeWidth/2, height: strokeWidth/2)
        )
        
        return path
    }
}

struct RedditIconShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // Reddit's "r/" logo shape
        let centerX = width * 0.5
        let centerY = height * 0.5
        
        // Main circle background
        let radius = width * 0.4
        path.addEllipse(in: CGRect(
            x: centerX - radius,
            y: centerY - radius,
            width: radius * 2,
            height: radius * 2
        ))
        
        // "r" letter shape (simplified)
        let letterWidth = radius * 0.8
        let letterHeight = radius * 1.2
        let letterX = centerX - letterWidth * 0.3
        let letterY = centerY - letterHeight * 0.4
        
        // Vertical line of "r"
        path.addRoundedRect(
            in: CGRect(x: letterX, y: letterY, width: letterWidth * 0.2, height: letterHeight),
            cornerSize: CGSize(width: letterWidth * 0.1, height: letterWidth * 0.1)
        )
        
        // Top curve of "r"
        path.addRoundedRect(
            in: CGRect(x: letterX, y: letterY, width: letterWidth * 0.7, height: letterHeight * 0.25),
            cornerSize: CGSize(width: letterHeight * 0.125, height: letterHeight * 0.125)
        )
        
        return path
    }
}

struct WhatsAppIconShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // Speech bubble with phone icon inside
        let bubbleWidth = width * 0.85
        let bubbleHeight = height * 0.7
        let bubbleX = width * 0.075
        let bubbleY = height * 0.1
        
        // Main speech bubble
        path.addRoundedRect(
            in: CGRect(x: bubbleX, y: bubbleY, width: bubbleWidth, height: bubbleHeight),
            cornerSize: CGSize(width: bubbleHeight * 0.25, height: bubbleHeight * 0.25)
        )
        
        // Tail of the speech bubble
        path.move(to: CGPoint(x: bubbleX + bubbleWidth * 0.15, y: bubbleY + bubbleHeight))
        path.addLine(to: CGPoint(x: bubbleX, y: height * 0.9))
        path.addLine(to: CGPoint(x: bubbleX + bubbleWidth * 0.3, y: bubbleY + bubbleHeight))
        path.closeSubpath()
        
        // Phone handset shape inside the bubble
        let phoneWidth = bubbleWidth * 0.4
        let phoneHeight = bubbleHeight * 0.6
        let phoneX = bubbleX + (bubbleWidth - phoneWidth) / 2
        let phoneY = bubbleY + (bubbleHeight - phoneHeight) / 2
        
        // Phone receiver (curved shape)
        path.move(to: CGPoint(x: phoneX + phoneWidth * 0.2, y: phoneY))
        path.addCurve(
            to: CGPoint(x: phoneX + phoneWidth * 0.8, y: phoneY + phoneHeight),
            control1: CGPoint(x: phoneX + phoneWidth * 0.7, y: phoneY + phoneHeight * 0.2),
            control2: CGPoint(x: phoneX + phoneWidth * 0.3, y: phoneY + phoneHeight * 0.8)
        )
        path.addCurve(
            to: CGPoint(x: phoneX + phoneWidth * 0.2, y: phoneY),
            control1: CGPoint(x: phoneX + phoneWidth * 0.6, y: phoneY + phoneHeight * 0.9),
            control2: CGPoint(x: phoneX + phoneWidth * 0.4, y: phoneY + phoneHeight * 0.1)
        )
        
        return path
    }
}

struct TikTokIconShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        // Create the TikTok musical note/stylized "d" shape
        // Main body of the note
        let centerX = width * 0.35
        let centerY = height * 0.7
        let radius = width * 0.15
        
        // Add the circular part (note head)
        path.addEllipse(in: CGRect(
            x: centerX - radius,
            y: centerY - radius,
            width: radius * 2,
            height: radius * 2
        ))
        
        // Add the stem going up
        let stemWidth = width * 0.08
        let stemHeight = height * 0.55
        path.addRoundedRect(
            in: CGRect(
                x: centerX + radius - stemWidth/2,
                y: centerY - stemHeight,
                width: stemWidth,
                height: stemHeight
            ),
            cornerSize: CGSize(width: stemWidth/2, height: stemWidth/2)
        )
        
        // Add the characteristic curve at the top
        let curveStartX = centerX + radius - stemWidth/2
        let curveStartY = centerY - stemHeight
        
        path.move(to: CGPoint(x: curveStartX, y: curveStartY))
        path.addCurve(
            to: CGPoint(x: width * 0.75, y: height * 0.25),
            control1: CGPoint(x: width * 0.55, y: curveStartY),
            control2: CGPoint(x: width * 0.75, y: height * 0.35)
        )
        
        path.addCurve(
            to: CGPoint(x: width * 0.65, y: height * 0.15),
            control1: CGPoint(x: width * 0.75, y: height * 0.2),
            control2: CGPoint(x: width * 0.7, y: height * 0.15)
        )
        
        path.addCurve(
            to: CGPoint(x: curveStartX + stemWidth, y: curveStartY),
            control1: CGPoint(x: width * 0.6, y: height * 0.15),
            control2: CGPoint(x: width * 0.5, y: curveStartY)
        )
        
        return path
    }
}

struct SocialMediaIconView: View {
    let platform: SocialMediaPlatform
    let size: CGFloat
    
    init(platform: SocialMediaPlatform, size: CGFloat = 40) {
        self.platform = platform
        self.size = size
    }
    
    /// True when the platform draws its own complete mark — a logo image, or a
    /// shape that already carries its own background. Those must NOT get a
    /// coloured disc behind them: the result was a logo sitting on a circle
    /// sitting on a card, three stacked layers with a glow around them.
    private var drawsOwnBackground: Bool {
        switch platform {
        case .facebook, .instagram, .twitter, .threads, .tiktok, .linkedin, .reddit:
            return true
        case .slack, .email, .iosMessages, .microsoftTeams, .whatsapp,
             .youtube, .pinterest, .telegram, .discord, .googleBusiness, .productListing:
            return false
        }
    }

    var body: some View {
        ZStack {
            if !drawsOwnBackground {
                Circle()
                    .fill(platform.primaryColor)
                    .frame(width: size, height: size)
            }
            
            // Use custom logo images from Assets
            switch platform {
            case .facebook:
                Image("Facebook")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size * 1.2, height: size * 1.2)
                
            case .instagram:
                Image("instagram")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size * 1.2, height: size * 1.2)
                
            case .twitter:
                Image("x")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size * 1.2, height: size * 1.2)
                
            case .threads:
                Image("Threads")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size * 1.2, height: size * 1.2)
                
            case .tiktok:
                Image("TikTok")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size * 1.2, height: size * 1.2)
                
            case .linkedin:
                // Use a custom LinkedIn icon with proper branding
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.15)
                        .fill(Color(red: 0.04, green: 0.4, blue: 0.76)) // LinkedIn blue
                        .frame(width: size * 1.2, height: size * 1.2)
                    
                    // LinkedIn "in" text
                    Text("in")
                        .font(.system(size: size * 0.6, weight: .bold, design: .default))
                        .foregroundColor(.white)
                }
            
            case .slack:
                // Slack's mark is a four-colour pinwheel, not a hash character.
                // An SF "number" glyph read as a generic hashtag next to the
                // real Instagram and TikTok marks.
                SlackPinwheel(size: size * 0.62)
            
            case .email:
                Image(systemName: "envelope.fill")
                    .font(.system(size: size * 0.5, weight: .regular))
                    .foregroundColor(.white)
            
            case .iosMessages:
                Image(systemName: "message.fill")
                    .font(.system(size: size * 0.5, weight: .regular))
                    .foregroundColor(.white)
            
            case .microsoftTeams:
                // Teams is a "T" monogram; a video camera was reading as
                // FaceTime or Zoom.
                Text("T")
                    .font(.system(size: size * 0.58, weight: .semibold, design: .default))
                    .foregroundColor(.white)
            
            case .reddit:
                // Use a custom Reddit icon since the asset might be just a red circle
                ZStack {
                    Circle()
                        .fill(Color(red: 1.0, green: 0.27, blue: 0.0)) // Reddit orange
                        .frame(width: size * 1.2, height: size * 1.2)
                    
                    // Simple "r/" text to represent Reddit
                    Text("r/")
                        .font(.system(size: size * 0.5, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
            
            case .youtube:
                Image(systemName: "play.fill")
                    .font(.system(size: size * 0.42, weight: .bold))
                    .foregroundColor(.white)

            case .pinterest:
                Text("P")
                    .font(.system(size: size * 0.58, weight: .bold, design: .serif))
                    .foregroundColor(.white)

            case .telegram:
                Image(systemName: "paperplane.fill")
                    .font(.system(size: size * 0.46, weight: .medium))
                    .foregroundColor(.white)
                    .offset(x: -size * 0.02)

            case .discord:
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: size * 0.44, weight: .medium))
                    .foregroundColor(.white)

            case .googleBusiness:
                Image(systemName: "storefront.fill")
                    .font(.system(size: size * 0.46, weight: .medium))
                    .foregroundColor(.white)

            case .productListing:
                Image(systemName: "tag.fill")
                    .font(.system(size: size * 0.44, weight: .medium))
                    .foregroundColor(.white)

            case .whatsapp:
                // Bubble first, handset inside — a bare handset read as the
                // Phone app.
                ZStack {
                    Image(systemName: "bubble.fill")
                        .font(.system(size: size * 0.62, weight: .regular))
                        .foregroundColor(.white)
                    Image(systemName: "phone.fill")
                        .font(.system(size: size * 0.26, weight: .bold))
                        .foregroundColor(Color(red: 0.15, green: 0.68, blue: 0.38))
                        .offset(y: -size * 0.03)
                }
            }
        }
    }
}

#Preview {
    HStack(spacing: 20) {
        ForEach(SocialMediaPlatform.allCases) { platform in
            SocialMediaIconView(platform: platform, size: 60)
        }
    }
    .padding()
}

// MARK: - Slack pinwheel

/// Four rounded bars in a pinwheel, in Slack's own colours. Close enough to be
/// recognised at 40px, which a hash character was not.
private struct SlackPinwheel: View {
    let size: CGFloat

    private let blue   = Color(red: 0.21, green: 0.77, blue: 0.94)
    private let green  = Color(red: 0.18, green: 0.71, blue: 0.49)
    private let yellow = Color(red: 0.93, green: 0.70, blue: 0.18)
    private let red    = Color(red: 0.88, green: 0.12, blue: 0.35)

    var body: some View {
        let bar = size * 0.26
        let long = size * 0.62
        let gap = size * 0.09

        ZStack {
            Capsule().fill(green)
                .frame(width: long, height: bar)
                .offset(x: gap, y: -gap - bar * 0.5)

            Capsule().fill(yellow)
                .frame(width: bar, height: long)
                .offset(x: gap + bar * 0.5, y: gap)

            Capsule().fill(red)
                .frame(width: long, height: bar)
                .offset(x: -gap, y: gap + bar * 0.5)

            Capsule().fill(blue)
                .frame(width: bar, height: long)
                .offset(x: -gap - bar * 0.5, y: -gap)
        }
        .frame(width: size, height: size)
    }
}
