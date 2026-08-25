import SwiftUI

/// The onboarding story: introduction → climax → conclusion.
///
/// v1.0 had eleven screens, five of which were social-media *trivia quizzes*
/// the user had to answer correctly before reaching the app. The length was
/// never the problem — the content was. Nothing there made the user reflect on
/// their own situation, so nothing built the momentum a paywall needs.
///
/// Every screen here has a job: name the pain, show them their own numbers, let
/// them sell themselves, let them *use* the thing, then celebrate at the peak.
struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var model = OnboardingModel()
    @State private var showingLanguagePicker = false

    private let lastStep = 29

    var body: some View {
        ZStack {
            AppColor.background.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                stepContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                    .id(model.step)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.9), value: model.step)
        .sheet(isPresented: $showingLanguagePicker) {
            LanguagePickerView(selected: model.language) { model.language = $0 }
        }
    }

    // MARK: - Chrome

    private var topBar: some View {
        HStack(spacing: 12) {
            if model.step > 0 {
                Button {
                    HapticManager.shared.lightImpact()
                    model.step -= 1
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(AppColor.inkSoft)
                        .frame(width: 34, height: 34)
                        .background(AppColor.surfaceAlt, in: Circle())
                }
            }

            ProgressBar(progress: Double(model.step) / Double(lastStep))

            Text("\(min(model.step + 1, lastStep + 1))/\(lastStep + 1)")
                .font(AppFont.caption(11))
                .foregroundStyle(AppColor.inkFaint)
                .monospacedDigit()
        }
        .padding(.horizontal, Metric.gutter)
        .padding(.top, 10)
        .padding(.bottom, 6)
    }

    // MARK: - Router

    @ViewBuilder
    private var stepContent: some View {
        switch model.step {
        // ── Act 1: introduction ──────────────────────────────────────────
        case 0:  welcome
        case 1:  problem
        case 2:  solution
        case 3:  OnboardingWhatItWritesStep { advance() }
        case 4:  OnboardingWhoItsForStep { advance() }
        case 5:  personaStep
        case 6:  nameStep
        case 7:  frequencyStep
        case 8:  timeStep
        case 9:  bombshell
        case 10: bridge

        // ── Act 1: the question bank ─────────────────────────────────────
        case 11: blockersStep
        case 12: blockersReflection
        case 13: topicsStep
        case 14: platformStep
        case 15: languageStep
        case 16: goalStep
        case 17: finalReflection

        // ── Act 2: the climax ────────────────────────────────────────────
        case 18: climaxIntro
        case 19: OnboardingDemoStep(model: model) { advance() }
        case 20: celebration

        // ── Act 3: the conclusion ────────────────────────────────────────
        case 21: OnboardingLoadingStep(name: model.firstName) { advance() }
        case 22: personalSummary
        case 23: OnboardingDailyLifeStep(model: model) { advance() }
        case 24: OnboardingAdvantagesStep { advance() }
        case 25: OnboardingFeatureShowcaseStep { advance() }
        case 26: commitmentStep
        case 27: commitmentAffirmation
        case 28: notificationsStep
        default: finalSnapshot
        }
    }

    private func advance() {
        HapticManager.shared.lightImpact()
        model.step += 1
    }

    private func finish() {
        HapticManager.shared.success()
        appState.saveProfile(topics: Array(model.topics), primaryPlatform: model.platform)
        appState.saveName(model.name)
        appState.saveTimeEstimate(hoursPerYear: model.hoursPerYear)
        appState.setOutputLanguage(model.language)
        appState.completeOnboarding()
    }

    // MARK: - Screen 1 · Welcome

    private var welcome: some View {
        StoryScreen(cta: "Hey 👋", action: advance) {
            VStack(spacing: 26) {
                Spacer()
                MicOrb().frame(width: 160, height: 160)
                VStack(spacing: 12) {
                    Text("Hey there.")
                        .font(AppFont.display(40))
                        .foregroundStyle(AppColor.ink)
                    Text("Got a minute? Let's make posting\nthe easiest part of your day.")
                        .font(AppFont.body(17))
                        .foregroundStyle(AppColor.inkSoft)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }
                Spacer()
                Spacer()
            }
        }
    }

    // MARK: - Screens 2–3 · Problem, solution

    private var problem: some View {
        StoryScreen(cta: "That's me", action: advance) {
            VStack(alignment: .leading, spacing: 22) {
                Spacer()
                Text("😮‍💨").font(.system(size: 58))
                Text("You had the photo.\nThen you stared at\nthe caption box.")
                    .font(AppFont.display(32))
                    .foregroundStyle(AppColor.ink)
                    .lineSpacing(4)
                Text("Twenty minutes later you either posted something you didn't love — or you didn't post at all.")
                    .font(AppFont.body(17))
                    .foregroundStyle(AppColor.inkSoft)
                    .lineSpacing(3)
                Spacer()
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var solution: some View {
        StoryScreen(cta: "Show me", action: advance) {
            VStack(alignment: .leading, spacing: 22) {
                Spacer()
                Text("🎙️").font(.system(size: 58))
                Text("So just say it\nout loud instead.")
                    .font(AppFont.display(34))
                    .foregroundStyle(AppColor.ink)
                    .lineSpacing(4)
                Text("Talk for ten seconds like you'd tell a friend. We turn it into something ready to send — a caption, a message, or a whole email.")
                    .font(AppFont.body(17))
                    .foregroundStyle(AppColor.inkSoft)
                    .lineSpacing(3)
                Spacer()
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// One question, asked once, that changes the wording of everything after
    /// it. A shop owner and someone who finds typing painful are not moved by
    /// the same sentence.
    private var personaStep: some View {
        QuestionScreen(
            emoji: "👋",
            title: "Which one sounds most like you?",
            subtitle: "So the rest of this is about your situation, not somebody else's.",
            canContinue: model.persona != nil,
            onContinue: advance
        ) {
            VStack(spacing: 10) {
                ForEach(OnboardingPersona.allCases) { option in
                    AnswerRow(emoji: option.emoji, title: option.rawValue,
                              isSelected: model.persona == option) {
                        model.persona = option
                    }
                }
            }
        }
    }

    // MARK: - Screen 4 · Name

    private var nameStep: some View {
        OnboardingNameStep(name: $model.name, onContinue: advance)
    }

    // MARK: - Screens 5–6 · Setup for the bombshell

    private var frequencyStep: some View {
        QuestionScreen(
            emoji: "📲",
            title: "How often do you post?",
            subtitle: "Be honest — there's no wrong answer.",
            canContinue: model.postFrequency != nil,
            onContinue: advance
        ) {
            VStack(spacing: 10) {
                ForEach(PostFrequency.allCases) { option in
                    AnswerRow(emoji: option.emoji, title: option.rawValue,
                              isSelected: model.postFrequency == option) {
                        model.postFrequency = option
                    }
                }
            }
        }
    }

    private var timeStep: some View {
        QuestionScreen(
            emoji: "⏱️",
            title: "How long does one caption take you?",
            subtitle: "From opening the app to hitting post.",
            canContinue: model.minutesPerCaption != nil,
            onContinue: advance
        ) {
            VStack(spacing: 10) {
                ForEach(CaptionTime.allCases) { option in
                    AnswerRow(emoji: option.emoji, title: option.rawValue,
                              isSelected: model.minutesPerCaption == option) {
                        model.minutesPerCaption = option
                    }
                }
            }
        }
    }

    // MARK: - Screen 7 · The bombshell

    private var bombshell: some View {
        OnboardingBombshellStep(model: model, onContinue: advance)
    }

    // MARK: - Screen 8 · The bridge

    private var bridge: some View {
        StoryScreen(cta: "Let's do it", action: advance) {
            VStack(alignment: .leading, spacing: 22) {
                Spacer()
                Text("🌤️").font(.system(size: 58))
                Text("It doesn't have\nto be that way.")
                    .font(AppFont.display(33))
                    .foregroundStyle(AppColor.ink)
                    .lineSpacing(4)
                Text(model.persona?.bridgeLine(name: model.firstName)
                     ?? "Give us thirty seconds of talking and you'll have a caption, \(model.firstName).")
                    .font(AppFont.body(17))
                    .foregroundStyle(AppColor.inkSoft)
                    .lineSpacing(3)
                Spacer()
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Screens 9–13 · The question bank

    private var blockersStep: some View {
        QuestionScreen(
            emoji: "🚧",
            title: "What stops you from posting?",
            subtitle: "Pick everything that sounds like you.",
            canContinue: !model.blockers.isEmpty,
            onContinue: advance
        ) {
            VStack(spacing: 10) {
                ForEach(OnboardingContent.blockers, id: \.self) { blocker in
                    AnswerRow(emoji: nil, title: blocker,
                              isSelected: model.blockers.contains(blocker)) {
                        if model.blockers.contains(blocker) {
                            model.blockers.remove(blocker)
                        } else {
                            model.blockers.insert(blocker)
                        }
                    }
                }
            }
        }
    }

    /// Mirrors their answers straight back. The user reads their own words in
    /// our voice and feels understood — that's the whole job of this screen.
    private var blockersReflection: some View {
        StoryScreen(cta: "Yeah, exactly", action: advance) {
            VStack(alignment: .leading, spacing: 20) {
                Spacer()
                Text("💬").font(.system(size: 52))
                Text("So posting feels like\nhomework right now.")
                    .font(AppFont.display(30))
                    .foregroundStyle(AppColor.ink)
                    .lineSpacing(4)

                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(model.blockers).sorted(), id: \.self) { blocker in
                        HStack(spacing: 10) {
                            Image(systemName: "quote.opening")
                                .font(.system(size: 12))
                                .foregroundStyle(AppColor.coral)
                            Text(blocker)
                                .font(AppFont.body(16))
                                .foregroundStyle(AppColor.ink)
                        }
                        .padding(.horizontal, 15)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppColor.surface, in: RoundedRectangle(cornerRadius: 14))
                    }
                }

                Text("None of that is a writing problem. It's a blank-page problem.")
                    .font(AppFont.body(16))
                    .foregroundStyle(AppColor.inkSoft)
                    .lineSpacing(3)
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var topicsStep: some View {
        QuestionScreen(
            emoji: "✨",
            title: "What do you post about?",
            subtitle: "So your captions sound like your world.",
            canContinue: !model.topics.isEmpty,
            onContinue: advance
        ) {
            FlowLayout(spacing: 10) {
                ForEach(OnboardingContent.topics, id: \.self) { topic in
                    ChoiceChip(title: topic, isSelected: model.topics.contains(topic)) {
                        if model.topics.contains(topic) {
                            model.topics.remove(topic)
                        } else {
                            model.topics.insert(topic)
                        }
                    }
                }
            }
        }
    }

    private var platformStep: some View {
        QuestionScreen(
            emoji: "📱",
            title: "Where do you post most?",
            subtitle: "We'll put this one first every time.",
            canContinue: model.platform != nil,
            onContinue: advance
        ) {
            FlowLayout(spacing: 10) {
                ForEach(SocialMediaPlatform.onboardingChoices) { option in
                    ChoiceChip(title: option.displayName, isSelected: model.platform == option) {
                        model.platform = option
                    }
                }
            }
        }
    }

    /// Asked separately from "where do you post", because the two are genuinely
    /// independent — plenty of people speak one language and post in another to
    /// reach a bigger audience. Most users never think to look for this in
    /// settings, so it is offered once, here.
    private var languageStep: some View {
        QuestionScreen(
            emoji: "🌍",
            title: "What language should your posts be in?",
            subtitle: "You can still talk in any language you like — this is just what comes out.",
            canContinue: true,
            onContinue: advance
        ) {
            VStack(alignment: .leading, spacing: 14) {
                FlowLayout(spacing: 10) {
                    ForEach(OutputLanguage.popular) { option in
                        ChoiceChip(title: "\(option.flag)  \(option.shortLabel)",
                                   isSelected: model.language == option) {
                            model.language = option
                        }
                    }
                }

                Button {
                    HapticManager.shared.lightImpact()
                    showingLanguagePicker = true
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "magnifyingglass").font(.system(size: 12, weight: .semibold))
                        Text("See all languages").font(AppFont.label(15))
                    }
                    .foregroundStyle(AppColor.coral)
                }

                if !OutputLanguage.popular.contains(model.language) {
                    Text("\(model.language.flag)  \(model.language.nativeName)")
                        .font(AppFont.label(15))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 11)
                        .background(Capsule().fill(AppColor.heroGradient))
                }
            }
        }
    }

    private var goalStep: some View {
        QuestionScreen(
            emoji: "🎯",
            title: "If posting took 30 seconds, what would change?",
            subtitle: "Pick the one that matters most.",
            canContinue: model.goal != nil,
            onContinue: advance
        ) {
            VStack(spacing: 10) {
                ForEach(OnboardingContent.goals, id: \.self) { goal in
                    AnswerRow(emoji: nil, title: goal, isSelected: model.goal == goal) {
                        model.goal = goal
                    }
                }
            }
        }
    }

    private var finalReflection: some View {
        OnboardingReflectionStep(model: model, onContinue: advance)
    }

    // MARK: - Screens 15–17 · The climax

    private var climaxIntro: some View {
        StoryScreen(cta: "Try it", action: advance) {
            VStack(alignment: .leading, spacing: 22) {
                Spacer()
                Text("👇").font(.system(size: 58))
                Text("Enough talking\nabout it.")
                    .font(AppFont.display(34))
                    .foregroundStyle(AppColor.ink)
                    .lineSpacing(4)
                Text("Let's make your first caption right now, before you've paid a cent. Takes about ten seconds.")
                    .font(AppFont.body(17))
                    .foregroundStyle(AppColor.inkSoft)
                    .lineSpacing(3)
                Spacer()
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// The emotional peak — and therefore where the review prompt goes.
    /// Most apps ask at the end, when energy has drained. This asks the moment
    /// the user has just made something and feels good about it.
    private var celebration: some View {
        OnboardingCelebrationStep(name: model.firstName) {
            appState.requestReviewNow()
            advance()
        }
    }

    // MARK: - Screens 19–23 · The conclusion

    private var personalSummary: some View {
        OnboardingSummaryStep(model: model, onContinue: advance)
    }

    private var commitmentStep: some View {
        QuestionScreen(
            emoji: "🤝",
            title: "How committed are you to posting consistently?",
            subtitle: "Last question, promise.",
            canContinue: model.commitment != nil,
            onContinue: advance
        ) {
            VStack(spacing: 10) {
                ForEach(Commitment.allCases) { option in
                    AnswerRow(emoji: option.emoji, title: option.rawValue,
                              isSelected: model.commitment == option) {
                        model.commitment = option
                    }
                }
            }
        }
    }

    private var commitmentAffirmation: some View {
        StoryScreen(cta: "Continue", action: advance) {
            VStack(alignment: .leading, spacing: 22) {
                Spacer()
                Text(model.commitment?.emoji ?? "👍").font(.system(size: 58))
                Text(model.commitment?.affirmation(name: model.firstName) ?? "")
                    .font(AppFont.display(27))
                    .foregroundStyle(AppColor.ink)
                    .lineSpacing(5)
                Spacer()
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var notificationsStep: some View {
        OnboardingNotificationsStep(onContinue: advance)
    }

    private var finalSnapshot: some View {
        OnboardingSnapshotStep(model: model, onFinish: finish)
    }
}

// MARK: - Progress bar

private struct ProgressBar: View {
    let progress: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(AppColor.hairline)
                Capsule()
                    .fill(AppColor.heroGradient)
                    .frame(width: max(8, geo.size.width * min(max(progress, 0), 1)))
                    .animation(.spring(response: 0.45, dampingFraction: 0.85), value: progress)
            }
        }
        .frame(height: 6)
    }
}

// MARK: - Animated mic orb

/// Breathing rings behind the mic. Signals "this app listens" without a
/// paragraph explaining it.
struct MicOrb: View {
    @State private var pulse = false

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { ring in
                Circle()
                    .fill(AppColor.coral.opacity(0.12))
                    .scaleEffect(pulse ? 1.0 + Double(ring) * 0.16 : 0.82)
                    .opacity(pulse ? 0 : 0.7)
                    .animation(
                        .easeOut(duration: 2.4).repeatForever(autoreverses: false)
                            .delay(Double(ring) * 0.8),
                        value: pulse
                    )
            }

            Circle()
                .fill(AppColor.heroGradient)
                .frame(width: 106, height: 106)
                .shadow(color: AppColor.coral.opacity(0.45), radius: 24, y: 10)

            Image(systemName: "mic.fill")
                .font(.system(size: 40, weight: .medium))
                .foregroundStyle(.white)
        }
        .onAppear { pulse = true }
    }
}

extension SocialMediaPlatform {
    /// The platforms worth asking about up front. The full list still shows later.
    static var onboardingChoices: [SocialMediaPlatform] {
        [.instagram, .tiktok, .facebook, .linkedin, .twitter, .threads, .whatsapp, .reddit]
    }
}
