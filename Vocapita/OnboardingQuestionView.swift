import SwiftUI

struct OnboardingQuestionView: View {
    let question: String
    let options: [QuestionOption]
    @State private var selectedOption: QuestionOption?
    @State private var showingAnswer = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Question text
            Text(question)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .minimumScaleFactor(0.7)
                .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                .padding(.horizontal, 16)
            
            // Answer options
            VStack(spacing: 12) {
                ForEach(options, id: \.id) { option in
                    QuestionOptionButton(
                        option: option,
                        isSelected: selectedOption?.id == option.id,
                        showingAnswer: showingAnswer
                    ) {
                        selectOption(option)
                    }
                }
            }
            .padding(.horizontal, 16)
            
            // Explanation (shown after selection)
            if showingAnswer, let selected = selectedOption {
                VStack(spacing: 12) {
                    Text(selected.isCorrect ? "✅ Correct!" : "❌ Not quite...")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(selected.explanation)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .minimumScaleFactor(0.8)
                        .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)
                }
                .padding(.horizontal, 16)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: showingAnswer)
    }
    
    private func selectOption(_ option: QuestionOption) {
        guard selectedOption == nil else { return }
        
        selectedOption = option
        
        // Add haptic feedback
        if option.isCorrect {
            HapticManager.shared.success()
        } else {
            HapticManager.shared.warning()
        }
        
        // Show answer after a brief delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            showingAnswer = true
        }
    }
}

struct QuestionOptionButton: View {
    let option: QuestionOption
    let isSelected: Bool
    let showingAnswer: Bool
    let action: () -> Void
    
    var backgroundColor: Color {
        if showingAnswer {
            if isSelected {
                return option.isCorrect ? .green : .red
            } else if option.isCorrect {
                return .green.opacity(0.7)
            } else {
                return .white.opacity(0.2)
            }
        } else if isSelected {
            return .white.opacity(0.3)
        } else {
            return .white.opacity(0.15)
        }
    }
    
    var textColor: Color {
        return .white
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(option.text)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(textColor)
                    .multilineTextAlignment(.leading)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .minimumScaleFactor(0.8)
                
                Spacer()
                
                if showingAnswer && option.isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                } else if showingAnswer && isSelected && !option.isCorrect {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(backgroundColor)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
            .scaleEffect(isSelected ? 0.98 : 1.0)
        }
        .disabled(showingAnswer)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: showingAnswer)
    }
}

struct QuestionOption {
    let id = UUID()
    let text: String
    let isCorrect: Bool
    let explanation: String
}

// MARK: - Question Data

extension QuestionOption {
    static let socialMediaFrequencyOptions = [
        QuestionOption(
            text: "1x per day",
            isCorrect: false,
            explanation: "Most successful creators post multiple times daily to maximize reach and engagement across different time zones."
        ),
        QuestionOption(
            text: "5x per day",
            isCorrect: true,
            explanation: "Perfect! Studies show 3-5 posts per day is the sweet spot for maximum engagement without overwhelming your audience."
        ),
        QuestionOption(
            text: "10x per day",
            isCorrect: false,
            explanation: "That's too much! Over-posting can lead to audience fatigue and reduced engagement. Quality over quantity works better."
        )
    ]
    
    static let contentCreationTimeOptions = [
        QuestionOption(
            text: "5-10 minutes",
            isCorrect: false,
            explanation: "Most creators spend much longer creating quality content that resonates with their audience."
        ),
        QuestionOption(
            text: "30-60 minutes",
            isCorrect: false,
            explanation: "Close, but successful creators often invest even more time to ensure their content stands out."
        ),
        QuestionOption(
            text: "2-3 hours",
            isCorrect: true,
            explanation: "Exactly! Top creators spend 2-3 hours daily on content creation, planning, and optimization across platforms."
        )
    ]
    
    static let platformDifferencesOptions = [
        QuestionOption(
            text: "Same content works everywhere",
            isCorrect: false,
            explanation: "Each platform has unique audiences, algorithms, and content preferences that require tailored approaches."
        ),
        QuestionOption(
            text: "Only hashtags need to change",
            isCorrect: false,
            explanation: "It's much more than hashtags! Tone, format, length, and style all need platform-specific optimization."
        ),
        QuestionOption(
            text: "Each platform needs unique optimization",
            isCorrect: true,
            explanation: "Absolutely! LinkedIn prefers professional tone, TikTok loves trends, Instagram wants visual appeal - each is different."
        )
    ]
    
    static let engagementBoostOptions = [
        QuestionOption(
            text: "50% more engagement",
            isCorrect: false,
            explanation: "AI-optimized content can achieve much higher engagement rates than just 50% improvement."
        ),
        QuestionOption(
            text: "200% more engagement",
            isCorrect: false,
            explanation: "Close, but studies show even greater improvements are possible with proper AI optimization."
        ),
        QuestionOption(
            text: "340% more engagement",
            isCorrect: true,
            explanation: "Exactly! Users report up to 340% more views and 250% more engagement with AI-optimized content."
        )
    ]
    
    static let bestPostingTimeOptions = [
        QuestionOption(
            text: "Early morning (6-8 AM)",
            isCorrect: false,
            explanation: "While morning posts can work, peak engagement varies by platform and audience demographics."
        ),
        QuestionOption(
            text: "It depends on your audience",
            isCorrect: true,
            explanation: "Perfect! The best posting time varies by platform, audience location, and demographics. Analytics are key!"
        ),
        QuestionOption(
            text: "Late evening (9-11 PM)",
            isCorrect: false,
            explanation: "Evening can be good for some platforms, but optimal timing depends on your specific audience."
        )
    ]
    
    static let contentTypePerformanceOptions = [
        QuestionOption(
            text: "Text posts perform best",
            isCorrect: false,
            explanation: "Text-only posts typically get lower engagement compared to visual and video content."
        ),
        QuestionOption(
            text: "Video content gets highest engagement",
            isCorrect: true,
            explanation: "Correct! Video content consistently outperforms other formats, with 1200% more shares than text and images combined."
        ),
        QuestionOption(
            text: "Images are the most engaging",
            isCorrect: false,
            explanation: "Images perform well, but video content typically generates significantly higher engagement rates."
        )
    ]
}

#Preview {
    ZStack {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.4, green: 0.2, blue: 0.8),
                Color.purple,
                Color(red: 0.7, green: 0.4, blue: 1.0),
                Color(red: 0.9, green: 0.7, blue: 1.0)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        
        OnboardingQuestionView(
            question: "How often do successful creators post on social media?",
            options: QuestionOption.socialMediaFrequencyOptions
        )
    }
}
