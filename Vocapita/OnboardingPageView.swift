import SwiftUI

struct OnboardingPageView: View {
    let title: String
    let subtitle: String
    let description: String
    let contentType: OnboardingContentType
    let backgroundGradient: LinearGradient
    let hasAnimation: Bool
    
    // Convenience initializer for backward compatibility
    init(title: String, subtitle: String, description: String, iconName: String, iconColor: Color, backgroundGradient: LinearGradient, hasAnimation: Bool = false) {
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.contentType = .icon(name: iconName, color: iconColor)
        self.backgroundGradient = backgroundGradient
        self.hasAnimation = hasAnimation
    }
    
    init(title: String, subtitle: String, description: String, contentType: OnboardingContentType, backgroundGradient: LinearGradient, hasAnimation: Bool = false) {
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.contentType = contentType
        self.backgroundGradient = backgroundGradient
        self.hasAnimation = hasAnimation
    }
    
    private var primaryColor: Color {
        switch contentType {
        case .icon(_, let color):
            return color
        case .customView(_):
            return .blue
        case .socialMediaComparison:
            return .green
        case .platformShowcase:
            return .purple
        case .engagementMetrics:
            return .blue
        case .question(_, _):
            return .white
        case .image(_, let color):
            return color
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Simplified particle effects (no duplicate background)
                subtleParticleBackground(geometry: geometry)
                
                // Modern full-screen layout with proper spacing
                VStack(spacing: 0) {
                    // Top safe area spacer
                    Spacer(minLength: geometry.safeAreaInsets.top + 20)
                    
                    // Visual Content Section - flexible height
                    visualContentSection(geometry: geometry)
                        .frame(height: geometry.size.height * 0.4)
                    
                    // Spacing between visual and text
                    Spacer().frame(height: geometry.size.height * 0.03)
                    
                    // Text Content Section - adaptive height
                    textContentSection(geometry: geometry)
                        .frame(maxHeight: geometry.size.height * 0.45)
                    
                    // Bottom spacer for navigation controls
                    Spacer(minLength: geometry.size.height * 0.08)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, adaptivePadding(for: geometry))
            }
        }
    }
    
    @ViewBuilder
    private func visualContentSection(geometry: GeometryProxy) -> some View {
        VStack {
            Spacer()
            
            switch contentType {
            case .icon(let name, let color):
                if name == "mic.circle.fill" || name == "waveform.circle.fill" {
                    // Use custom Vocapita logo for voice-related pages
                    iPhoneOptimizedVocapitaLogoView(iconColor: color, geometry: geometry)
                } else {
                    iPhoneOptimizedIconView(iconName: name, iconColor: color, geometry: geometry)
                }
                
            case .image(let name, let color):
                if name == "chart" {
                    iPhoneOptimizedChartView(imageName: name, imageColor: color, geometry: geometry)
                        .frame(maxWidth: .infinity, alignment: .center) // Ensure perfect centering
                        .clipped() // Prevent overflow
                } else {
                    iPhoneOptimizedImageView(imageName: name, imageColor: color, geometry: geometry)
                        .frame(maxWidth: .infinity) // Ensure full width centering
                        .clipped() // Prevent overflow
                }
                
            case .customView(let view):
                view
                    .frame(maxHeight: geometry.size.height * 0.25)
                
            case .socialMediaComparison:
                iPhoneSocialMediaComparisonView()
                
            case .platformShowcase:
                iPhonePlatformShowcaseView()
                
            case .engagementMetrics:
                iPhoneEngagementMetricsView(hasAnimation: hasAnimation)
            
            case .question(let questionText, let options):
                OnboardingQuestionView(question: questionText, options: options)
                    .frame(maxHeight: geometry.size.height * 0.7)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity) // Ensure the entire section is centered
    }
    
    @ViewBuilder
    private func textContentSection(geometry: GeometryProxy) -> some View {
        VStack(spacing: adaptiveSpacing(for: geometry)) {
            // Title - Responsive and readable
            Text(title)
                .font(.system(size: titleFontSize(for: geometry), weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [.white, .white.opacity(0.9)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .minimumScaleFactor(0.7)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            
            // Subtitle - Brand colored with proper scaling
            Text(subtitle)
                .font(.system(size: subtitleFontSize(for: geometry), weight: .semibold))
                .foregroundColor(.white.opacity(0.95))
                .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .minimumScaleFactor(0.8)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            
            // Description - Optimized body text
            Text(description)
                .font(.system(size: bodyFontSize(for: geometry), weight: .regular))
                .foregroundColor(.white.opacity(0.85))
                .shadow(color: .black.opacity(0.15), radius: 1, x: 0, y: 1)
                .multilineTextAlignment(.center)
                .lineSpacing(adaptiveLineSpacing(for: geometry))
                .lineLimit(nil)
                .minimumScaleFactor(0.7)
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
                .padding(.horizontal, adaptiveHorizontalPadding(for: geometry))
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 8)
    }
    
    @ViewBuilder
    private func subtleParticleBackground(geometry: GeometryProxy) -> some View {
        ForEach(0..<3, id: \.self) { index in
            Circle()
                .fill(primaryColor.opacity(0.04))
                .frame(width: 6, height: 6)
                .position(
                    x: CGFloat.random(in: 50...geometry.size.width - 50),
                    y: CGFloat.random(in: 100...geometry.size.height - 100)
                )
                .animation(
                    .easeInOut(duration: Double.random(in: 6...8))
                    .repeatForever(autoreverses: true)
                    .delay(Double(index) * 1.0),
                    value: Date().timeIntervalSince1970
                )
        }
    }
    
    // MARK: - Responsive Design Helpers
    private func adaptivePadding(for geometry: GeometryProxy) -> CGFloat {
        let screenWidth = geometry.size.width
        switch screenWidth {
        case 0...375: return 16    // iPhone SE, 12 mini
        case 376...414: return 20  // iPhone 12, 13, 14, 15
        default: return 24         // iPhone Plus, Pro Max
        }
    }
    
    private func adaptiveSpacing(for geometry: GeometryProxy) -> CGFloat {
        let screenHeight = geometry.size.height
        switch screenHeight {
        case 0...667: return 12   // iPhone SE
        case 668...844: return 16 // iPhone 12 mini, regular
        default: return 20        // iPhone Pro Max
        }
    }
    
    private func adaptiveLineSpacing(for geometry: GeometryProxy) -> CGFloat {
        let screenHeight = geometry.size.height
        return screenHeight > 800 ? 6 : 4
    }
    
    private func adaptiveHorizontalPadding(for geometry: GeometryProxy) -> CGFloat {
        let screenWidth = geometry.size.width
        switch screenWidth {
        case 0...375: return 8     // iPhone SE, 12 mini
        case 376...414: return 12  // iPhone 12, 13, 14, 15
        default: return 16         // iPhone Plus, Pro Max
        }
    }
    
    // MARK: - Responsive Font Sizes (Increased)
    private func titleFontSize(for geometry: GeometryProxy) -> CGFloat {
        let screenHeight = geometry.size.height
        let baseSize: CGFloat
        switch screenHeight {
        case 0...667: baseSize = 32    // iPhone SE, 8 (was 24)
        case 668...844: baseSize = 36  // iPhone 12 mini, 13 mini (was 28)
        case 845...926: baseSize = 40  // iPhone 12, 13, 14, 15 (was 30)
        default: baseSize = 44         // iPhone Pro Max (was 32)
        }
        return min(baseSize, geometry.size.width * 0.1)
    }
    
    private func subtitleFontSize(for geometry: GeometryProxy) -> CGFloat {
        let screenHeight = geometry.size.height
        let baseSize: CGFloat
        switch screenHeight {
        case 0...667: baseSize = 20    // iPhone SE, 8 (was 16)
        case 668...844: baseSize = 22  // iPhone 12 mini, 13 mini (was 18)
        case 845...926: baseSize = 24  // iPhone 12, 13, 14, 15 (was 20)
        default: baseSize = 26         // iPhone Pro Max (was 22)
        }
        return min(baseSize, geometry.size.width * 0.065)
    }
    
    private func bodyFontSize(for geometry: GeometryProxy) -> CGFloat {
        let screenHeight = geometry.size.height
        let baseSize: CGFloat
        switch screenHeight {
        case 0...667: baseSize = 16    // iPhone SE, 8 (was 14)
        case 668...844: baseSize = 17  // iPhone 12 mini, 13 mini (was 15)
        case 845...926: baseSize = 18  // iPhone 12, 13, 14, 15 (was 16)
        default: baseSize = 19         // iPhone Pro Max (was 17)
        }
        return min(baseSize, geometry.size.width * 0.05)
    }
    
    // MARK: - iPhone-Optimized Visual Components
    @ViewBuilder
    private func iPhoneOptimizedChartView(imageName: String, imageColor: Color, geometry: GeometryProxy) -> some View {
        let chartSize: CGFloat = min(geometry.size.width * 0.75, min(geometry.size.height * 0.28, 280)) // Larger than standard but constrained to maintain layout balance
        
        ZStack {
            // Multiple pulse rings for more depth
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .stroke(imageColor.opacity(0.25 - Double(index) * 0.05), lineWidth: 2)
                    .frame(width: chartSize + CGFloat(index * 20), height: chartSize + CGFloat(index * 20))
                    .scaleEffect(hasAnimation ? 1.0 + sin(Date().timeIntervalSince1970 + Double(index) * 0.5) * 0.03 : 1.0)
                    .animation(
                        hasAnimation ? .easeInOut(duration: 2.0 + Double(index) * 0.3)
                        .repeatForever(autoreverses: true) : .none,
                        value: Date().timeIntervalSince1970
                    )
            }
            
            // Main background with gradient
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            imageColor.opacity(0.2),
                            imageColor.opacity(0.1),
                            imageColor.opacity(0.05)
                        ]),
                        center: .center,
                        startRadius: chartSize * 0.2,
                        endRadius: chartSize * 0.6
                    )
                )
                .frame(width: chartSize, height: chartSize)
                .shadow(color: imageColor.opacity(0.3), radius: 15, x: 0, y: 8)
            
            // Custom chart image with rounded corners
            Image(imageName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: chartSize * 0.7, height: chartSize * 0.7)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: imageColor.opacity(0.4), radius: 8, x: 0, y: 4)
                .scaleEffect(hasAnimation ? 1.0 + sin(Date().timeIntervalSince1970 * 1.2) * 0.05 : 1.0)
                .animation(
                    hasAnimation ? .easeInOut(duration: 1.8)
                    .repeatForever(autoreverses: true) : .none,
                    value: Date().timeIntervalSince1970
                )
        }
    }
    
    @ViewBuilder
    private func iPhoneOptimizedImageView(imageName: String, imageColor: Color, geometry: GeometryProxy) -> some View {
        let imageSize: CGFloat = min(geometry.size.width * 0.9, min(geometry.size.height * 0.35, 330)) // Slightly larger but still centered and constrained
        
        ZStack {
            // Multiple pulse rings for more depth
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .stroke(imageColor.opacity(0.25 - Double(index) * 0.05), lineWidth: 2)
                    .frame(width: imageSize + CGFloat(index * 20), height: imageSize + CGFloat(index * 20))
                    .scaleEffect(hasAnimation ? 1.0 + sin(Date().timeIntervalSince1970 + Double(index) * 0.5) * 0.03 : 1.0)
                    .animation(
                        hasAnimation ? .easeInOut(duration: 2.0 + Double(index) * 0.3)
                        .repeatForever(autoreverses: true) : .none,
                        value: Date().timeIntervalSince1970
                    )
            }
            
            // Main background with gradient
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            imageColor.opacity(0.2),
                            imageColor.opacity(0.1),
                            imageColor.opacity(0.05)
                        ]),
                        center: .center,
                        startRadius: imageSize * 0.2,
                        endRadius: imageSize * 0.6
                    )
                )
                .frame(width: imageSize, height: imageSize)
                .shadow(color: imageColor.opacity(0.3), radius: 15, x: 0, y: 8)
            
            // Custom image with rounded corners
            Image(imageName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: imageSize * 0.7, height: imageSize * 0.7)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: imageColor.opacity(0.4), radius: 8, x: 0, y: 4)
                .scaleEffect(hasAnimation ? 1.0 + sin(Date().timeIntervalSince1970 * 1.2) * 0.05 : 1.0)
                .animation(
                    hasAnimation ? .easeInOut(duration: 1.8)
                    .repeatForever(autoreverses: true) : .none,
                    value: Date().timeIntervalSince1970
                )
        }
    }
    
    @ViewBuilder
    private func iPhoneOptimizedIconView(iconName: String, iconColor: Color, geometry: GeometryProxy) -> some View {
        let iconSize: CGFloat = adaptiveIconSize(for: geometry)
        
        ZStack {
            // Subtle pulse rings
            ForEach(0..<2, id: \.self) { index in
                Circle()
                    .stroke(iconColor.opacity(0.15 - Double(index) * 0.05), lineWidth: 1.5)
                    .frame(width: iconSize + CGFloat(index * 16), height: iconSize + CGFloat(index * 16))
                    .scaleEffect(hasAnimation ? 1.0 + sin(Date().timeIntervalSince1970 + Double(index)) * 0.03 : 1.0)
            }
            
            // Modern card background
            RoundedRectangle(cornerRadius: iconSize * 0.25)
                .fill(.ultraThinMaterial)
                .frame(width: iconSize, height: iconSize)
                .overlay(
                    RoundedRectangle(cornerRadius: iconSize * 0.25)
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    iconColor.opacity(0.2),
                                    iconColor.opacity(0.05)
                                ]),
                                center: .center,
                                startRadius: 10,
                                endRadius: iconSize * 0.6
                            )
                        )
                )
                .shadow(color: iconColor.opacity(0.2), radius: 12, x: 0, y: 6)
            
            // Icon
            Image(systemName: iconName)
                .font(.system(size: iconSize * 0.35, weight: .medium))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [iconColor, iconColor.opacity(0.8)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
    
    @ViewBuilder
    private func iPhoneOptimizedVocapitaLogoView(iconColor: Color, geometry: GeometryProxy) -> some View {
        let logoSize: CGFloat = adaptiveLogoSize(for: geometry)
        
        ZStack {
            // Subtle pulse rings - larger and more prominent
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .stroke(iconColor.opacity(0.2 - Double(index) * 0.05), lineWidth: 2)
                    .frame(width: logoSize + CGFloat(index * 25), height: logoSize + CGFloat(index * 25))
                    .scaleEffect(hasAnimation ? 1.0 + sin(Date().timeIntervalSince1970 + Double(index) * 0.7) * 0.04 : 1.0)
            }
            
            // Custom Vocapita Logo - much larger, always rounded
            Image("VocapitaLogo")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: logoSize, height: logoSize)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.3), radius: 15, x: 0, y: 8)
                .scaleEffect(hasAnimation ? 1.0 + sin(Date().timeIntervalSince1970) * 0.02 : 1.0)
        }
    }
    
    private func adaptiveIconSize(for geometry: GeometryProxy) -> CGFloat {
        let screenHeight = geometry.size.height
        switch screenHeight {
        case 0...667: return 80    // iPhone SE
        case 668...844: return 100 // iPhone 12 mini, regular
        default: return 120        // iPhone Pro Max
        }
    }
    
    private func adaptiveLogoSize(for geometry: GeometryProxy) -> CGFloat {
        let screenHeight = geometry.size.height
        switch screenHeight {
        case 0...667: return 140   // iPhone SE - much larger
        case 668...844: return 160 // iPhone 12 mini, regular - much larger
        default: return 180        // iPhone Pro Max - much larger
        }
    }
    
    @ViewBuilder
    private func iPhoneSocialMediaComparisonView() -> some View {
        HStack(spacing: 12) {
            VStack(spacing: 6) {
                Text("Generic")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.red)
                
                CompactInstagramPost(
                    caption: "Check this out",
                    likes: 23,
                    isOptimized: false
                )
            }
            
            VStack(spacing: 6) {
                Text("Optimized")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.green)
                
                CompactInstagramPost(
                    caption: "🔥 Mind-blowing discovery! ✨",
                    likes: 1247,
                    isOptimized: true
                )
            }
        }
    }
    
    @ViewBuilder
    private func iPhonePlatformShowcaseView() -> some View {
        VStack(spacing: 0) {
            // Single logos image showing all platforms
            Image("logos")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: min(UIScreen.main.bounds.width * 0.85, 320))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: Color.purple.opacity(0.2), radius: 12, x: 0, y: 6)
                .scaleEffect(hasAnimation ? 1.0 : 0.9)
                .opacity(hasAnimation ? 1.0 : 0.7)
                .animation(
                    .spring(response: 0.8, dampingFraction: 0.7)
                    .delay(0.2),
                    value: hasAnimation
                )
        }
    }
    
    @ViewBuilder
    private func iPhoneEngagementMetricsView(hasAnimation: Bool) -> some View {
        HStack(spacing: 16) {
            CompactMetricCard(
                icon: "eye.fill",
                value: hasAnimation ? 340 : 0,
                suffix: "%",
                label: "Views",
                color: .blue
            )
            
            CompactMetricCard(
                icon: "heart.fill",
                value: hasAnimation ? 250 : 0,
                suffix: "%",
                label: "Likes",
                color: .red
            )
            
            CompactMetricCard(
                icon: "arrowshape.turn.up.right.fill",
                value: hasAnimation ? 180 : 0,
                suffix: "%",
                label: "Shares",
                color: .green
            )
        }
    }
    
    @ViewBuilder
    private func iconView(iconName: String, iconColor: Color, geometry: GeometryProxy) -> some View {
        ZStack {
            // Multiple pulse rings for more depth
            ForEach(0..<4, id: \.self) { index in
                Circle()
                    .stroke(iconColor.opacity(0.3 - Double(index) * 0.05), lineWidth: 2)
                    .frame(width: CGFloat(180 + index * 15), height: CGFloat(180 + index * 15))
                    .scaleEffect(1.0 + sin(Date().timeIntervalSince1970 + Double(index) * 0.5) * 0.02)
                    .animation(
                        .easeInOut(duration: 2.0 + Double(index) * 0.3)
                        .repeatForever(autoreverses: true),
                        value: Date().timeIntervalSince1970
                    )
            }
            
            // Main icon background with gradient
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            iconColor.opacity(0.3),
                            iconColor.opacity(0.1),
                            iconColor.opacity(0.05)
                        ]),
                        center: .center,
                        startRadius: 30,
                        endRadius: 80
                    )
                )
                .frame(width: 160, height: 160)
                .shadow(color: iconColor.opacity(0.3), radius: 20, x: 0, y: 10)
            
            // Icon with enhanced shadow
            Image(systemName: iconName)
                .font(.system(size: 60, weight: .medium))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [iconColor, iconColor.opacity(0.7)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: iconColor.opacity(0.5), radius: 8, x: 0, y: 4)
        }
    }
}

enum OnboardingContentType {
    case icon(name: String, color: Color)
    case image(name: String, color: Color)
    case customView(AnyView)
    case socialMediaComparison
    case platformShowcase
    case engagementMetrics
    case question(text: String, options: [QuestionOption])
}

struct OnboardingData {
    let title: String
    let subtitle: String
    let description: String
    let contentType: OnboardingContentType
    let hasAnimation: Bool
    
    // Convenience initializers for backward compatibility
    init(title: String, subtitle: String, description: String, iconName: String, iconColor: Color, hasAnimation: Bool = false) {
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.contentType = .icon(name: iconName, color: iconColor)
        self.hasAnimation = hasAnimation
    }
    
    init(title: String, subtitle: String, description: String, contentType: OnboardingContentType, hasAnimation: Bool = false) {
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.contentType = contentType
        self.hasAnimation = hasAnimation
    }
    
    static let pages: [OnboardingData] = [
        // Page 1: Welcome & Hook - More dynamic and engaging
        OnboardingData(
            title: "Your Voice\nHas Power",
            subtitle: "Let's Make It Viral",
            description: "Transform your voice into viral content across all platforms.",
            iconName: "mic.circle.fill",
            iconColor: .blue,
            hasAnimation: true
        ),
        
        // Page 2: Interactive Question
        OnboardingData(
            title: "Quick Question",
            subtitle: "Test Your Knowledge",
            description: "",
            contentType: .question(
                text: "How often do successful creators post on social media?",
                options: QuestionOption.socialMediaFrequencyOptions
            ),
            hasAnimation: false
        ),
        
        // Page 3: Engagement Question
        OnboardingData(
            title: "Challenge Time!",
            subtitle: "Guess the Impact",
            description: "",
            contentType: .question(
                text: "How much more engagement can AI-optimized content generate?",
                options: QuestionOption.engagementBoostOptions
            ),
            hasAnimation: false
        ),
        
        // Page 4: Recording Process - More modern recording icon
        OnboardingData(
            title: "Just Speak\nNaturally",
            subtitle: "Any Language, Any Topic",
            description: "No scripts needed. Speak in 50+ languages with AI understanding.",
            iconName: "waveform.circle.fill",
            iconColor: .green,
            hasAnimation: true
        ),
        
        // Page 5: Another Question
        OnboardingData(
            title: "Another Question",
            subtitle: "Platform Knowledge",
            description: "",
            contentType: .question(
                text: "What's the biggest difference between social media platforms?",
                options: QuestionOption.platformDifferencesOptions
            ),
            hasAnimation: false
        ),
        
        // Page 6: AI Magic - More modern AI representation
        OnboardingData(
            title: "AI Does the\nHeavy Lifting",
            subtitle: "Smart Analysis & Creation",
            description: "AI analyzes your speech and creates platform-specific content.",
            contentType: .image(name: "bot", color: .purple),
            hasAnimation: true
        ),
        
        // Page 7: Timing Question
        OnboardingData(
            title: "Timing Matters",
            subtitle: "When to Post?",
            description: "",
            contentType: .question(
                text: "When is the best time to post on social media?",
                options: QuestionOption.bestPostingTimeOptions
            ),
            hasAnimation: false
        ),
        
        // Page 8: Platform Showcase
        OnboardingData(
            title: "12 Platforms,\nPerfect Fit",
            subtitle: "Professional to Personal",
            description: "Each platform gets content tailored to its unique audience.",
            contentType: .platformShowcase,
            hasAnimation: true
        ),
        
        // Page 9: Content Type Question
        OnboardingData(
            title: "Final Question!",
            subtitle: "Content Strategy",
            description: "",
            contentType: .question(
                text: "Which type of content gets the highest engagement?",
                options: QuestionOption.contentTypePerformanceOptions
            ),
            hasAnimation: false
        ),
        
        // Page 10: Results Preview - More dynamic growth representation
        OnboardingData(
            title: "Watch Your\nEngagement Soar",
            subtitle: "More Views, More Success",
            description: "Users see 340% more views and 250% more engagement.",
            contentType: .image(name: "chart", color: .green),
            hasAnimation: true
        ),
        
        // Page 11: Call to Action - More exciting launch icon
        OnboardingData(
            title: "Ready to\nGo Viral?",
            subtitle: "Your Audience Awaits",
            description: "Join thousands of creators who've transformed their social media.",
            contentType: .image(name: "viral", color: .orange),
            hasAnimation: true
        )
    ]
}

#Preview {
    let page = OnboardingData.pages[0]
    return OnboardingPageView(
        title: page.title,
        subtitle: page.subtitle,
        description: page.description,
        contentType: page.contentType,
        backgroundGradient: LinearGradient(
            gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        ),
        hasAnimation: page.hasAnimation
    )
}
