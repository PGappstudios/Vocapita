import SwiftUI
import UserNotifications

// MARK: - Shared scaffolds

/// A narrative screen: content on top, one button at the bottom.
struct StoryScreen<Content: View>: View {
    let cta: String
    let action: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            content
                .padding(.horizontal, Metric.gutter + 4)

            PrimaryButton(title: cta, action: action)
                .padding(.horizontal, Metric.gutter)
                .padding(.bottom, 14)
        }
    }
}

/// A question screen: prompt, scrollable answers, button disabled until answered.
struct QuestionScreen<Content: View>: View {
    let emoji: String
    let title: String
    let subtitle: String
    let canContinue: Bool
    let onContinue: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(emoji).font(.system(size: 38))

                    Text(title)
                        .font(AppFont.display(28))
                        .foregroundStyle(AppColor.ink)
                        .lineSpacing(3)
                        .padding(.top, 12)

                    Text(subtitle)
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.inkSoft)
                        .padding(.top, 7)

                    content.padding(.top, 24)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Metric.gutter)
                .padding(.top, 18)
                .padding(.bottom, 16)
            }

            PrimaryButton(title: "Continue", isEnabled: canContinue, action: onContinue)
                .padding(.horizontal, Metric.gutter)
                .padding(.bottom, 14)
        }
    }
}

/// Full-width selectable answer.
struct AnswerRow: View {
    let emoji: String?
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            HapticManager.shared.lightImpact()
            action()
        } label: {
            HStack(spacing: 13) {
                if let emoji {
                    Text(emoji).font(.system(size: 21))
                }

                Text(title)
                    .font(AppFont.headline(16))
                    .foregroundStyle(isSelected ? .white : AppColor.ink)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 19))
                    .foregroundStyle(isSelected ? .white : AppColor.hairline)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 16).fill(AppColor.heroGradient)
                } else {
                    RoundedRectangle(cornerRadius: 16).fill(AppColor.surface)
                        .overlay(RoundedRectangle(cornerRadius: 16)
                            .stroke(AppColor.hairline, lineWidth: 1.5))
                }
            }
        }
        .buttonStyle(BouncyButtonStyle())
    }
}

// MARK: - Screen 4 · Name

/// Asking for a name early is the single highest-leverage screen in this flow.
/// Once we can address the user directly, everything after stops feeling like
/// an app and starts feeling like it was built for them.
struct OnboardingNameStep: View {
    @Binding var name: String
    let onContinue: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Spacer()

                Text("👋").font(.system(size: 52))

                Text("What should\nwe call you?")
                    .font(AppFont.display(34))
                    .foregroundStyle(AppColor.ink)
                    .lineSpacing(4)
                    .padding(.top, 14)

                Text("So this stops feeling like a robot wrote it.")
                    .font(AppFont.body(16))
                    .foregroundStyle(AppColor.inkSoft)
                    .padding(.top, 8)

                TextField("Your first name", text: $name)
                    .font(AppFont.title(22))
                    .foregroundStyle(AppColor.ink)
                    .textContentType(.givenName)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .focused($focused)
                    .onSubmit(onContinue)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 18)
                    .background(AppColor.surface, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16)
                        .stroke(focused ? AppColor.coral : AppColor.hairline,
                                lineWidth: focused ? 2 : 1.5))
                    .padding(.top, 28)

                Spacer()
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Metric.gutter + 4)

            // Skippable — a name is nice to have, not a gate.
            PrimaryButton(title: name.trimmingCharacters(in: .whitespaces).isEmpty ? "Skip" : "Continue",
                          action: onContinue)
                .padding(.horizontal, Metric.gutter)
                .padding(.bottom, 14)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { focused = true }
        }
    }
}

// MARK: - Screen 7 · The bombshell

/// Their own two answers, multiplied out. We are not telling them they have a
/// problem — we're showing the arithmetic and letting them land on it.
struct OnboardingBombshellStep: View {
    @ObservedObject var model: OnboardingModel
    let onContinue: () -> Void

    @State private var revealed = false
    @State private var counter = 0

    var body: some View {
        StoryScreen(cta: "Oof. Go on.", action: onContinue) {
            VStack(alignment: .leading, spacing: 0) {
                Spacer()

                Text("\(model.firstName), here's the math.")
                    .font(AppFont.body(17))
                    .foregroundStyle(AppColor.inkSoft)

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(counter)")
                        .font(.system(size: 82, weight: .heavy, design: .rounded))
                        .foregroundStyle(AppColor.coral)
                        .monospacedDigit()
                        .contentTransition(.numericText())

                    Text("hours")
                        .font(AppFont.display(30))
                        .foregroundStyle(AppColor.ink)
                }
                .padding(.top, 10)

                Text("is what you'll spend writing captions this year.")
                    .font(AppFont.display(23))
                    .foregroundStyle(AppColor.ink)
                    .lineSpacing(4)
                    .padding(.top, 4)

                Text("That's \(model.daysPerYearPhrase) of your life, staring at a blank box.")
                    .font(AppFont.body(16))
                    .foregroundStyle(AppColor.inkSoft)
                    .lineSpacing(3)
                    .padding(.top, 16)
                    .opacity(revealed ? 1 : 0)
                    .animation(.easeIn(duration: 0.5).delay(1.4), value: revealed)

                Spacer()
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onAppear {
            revealed = true
            animateCounter()
        }
    }

    /// Counting up sells the number far better than printing it. The user
    /// watches it climb and feels it.
    private func animateCounter() {
        let target = model.hoursPerYear
        guard target > 0 else { return }
        let steps = min(target, 40)
        let increment = max(1, target / steps)

        Timer.scheduledTimer(withTimeInterval: 0.032, repeats: true) { timer in
            withAnimation(.easeOut(duration: 0.1)) {
                counter = min(counter + increment, target)
            }
            if counter >= target {
                timer.invalidate()
                HapticManager.shared.success()
            }
        }
    }
}

// MARK: - Screen 14 · Final reflection

/// Lines fade in one at a time. The pacing forces the user to actually read
/// their own answers instead of skimming past them.
struct OnboardingReflectionStep: View {
    @ObservedObject var model: OnboardingModel
    let onContinue: () -> Void

    @State private var visibleLines = 0

    private var lines: [String] {
        var result = ["You post about \(model.topics.sorted().prefix(2).joined(separator: " and ").lowercased())."]
        if let platform = model.platform {
            result.append("Mostly on \(platform.displayName).")
        }
        result.append("Writing captions costs you \(model.hoursPerYear) hours a year.")
        if let goal = model.goal {
            result.append("And what you really want is to \(goal.lowercased()).")
        }
        result.append("We can fix the slow part.")
        return result
    }

    var body: some View {
        StoryScreen(cta: "That's it", action: onContinue) {
            VStack(alignment: .leading, spacing: 18) {
                Spacer()

                ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                    Text(line)
                        .font(AppFont.display(index == lines.count - 1 ? 28 : 24))
                        .foregroundStyle(index == lines.count - 1 ? AppColor.coral : AppColor.ink)
                        .lineSpacing(4)
                        .opacity(index < visibleLines ? 1 : 0)
                        .offset(y: index < visibleLines ? 0 : 12)
                        .animation(.easeOut(duration: 0.5), value: visibleLines)
                }

                Spacer()
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onAppear {
            for index in 0...lines.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.75) {
                    visibleLines = index
                    if index < lines.count { HapticManager.shared.lightImpact() }
                }
            }
        }
    }
}

// MARK: - Screens 16 · The in-onboarding experience

/// The climax: the user performs the core action before paying.
///
/// The caption shown is hand-written, not generated. That is deliberate — it
/// costs nothing per user, it can't fail on a bad network, and the quality is
/// guaranteed at the exact moment we most need to impress.
struct OnboardingDemoStep: View {
    @ObservedObject var model: OnboardingModel
    let onContinue: () -> Void

    @State private var phase: Phase = .waiting
    @State private var heldSeconds: Double = 0
    @State private var timer: Timer?

    private enum Phase { case waiting, listening, writing, done }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Text(headline)
                        .font(AppFont.display(27))
                        .foregroundStyle(AppColor.ink)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.top, 20)

                    Text(subhead)
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.inkSoft)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)

                    micButton.padding(.top, 36)

                    if phase == .done {
                        demoCaption.padding(.top, 32)
                    }
                }
                .padding(.horizontal, Metric.gutter)
                .padding(.bottom, 16)
            }

            if phase == .done {
                PrimaryButton(title: "Nice — what's next?", action: onContinue)
                    .padding(.horizontal, Metric.gutter)
                    .padding(.bottom, 14)
            }
        }
    }

    private var headline: String {
        switch phase {
        case .waiting:   return "Hold the button\nand say anything"
        case .listening: return "Keep going…"
        case .writing:   return "Writing it up…"
        case .done:      return "That's your caption"
        }
    }

    private var subhead: String {
        switch phase {
        case .waiting:   return "\"Just finished a great morning walk\" works fine."
        case .listening: return "Let go when you're done."
        case .writing:   return "One second."
        case .done:      return "This is an example — the real one uses your words."
        }
    }

    private var micButton: some View {
        ZStack {
            if phase == .listening {
                ForEach(0..<3, id: \.self) { ring in
                    Circle()
                        .stroke(AppColor.coral.opacity(0.3), lineWidth: 2)
                        .frame(width: 130 + CGFloat(ring) * 26)
                        .scaleEffect(1 + heldSeconds.truncatingRemainder(dividingBy: 1) * 0.1)
                }
            }

            Circle()
                .fill(phase == .listening ? AnyShapeStyle(AppColor.coral) : AnyShapeStyle(AppColor.heroGradient))
                .frame(width: 122, height: 122)
                .shadow(color: AppColor.coral.opacity(0.4), radius: 22, y: 8)
                .scaleEffect(phase == .listening ? 1.08 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: phase)

            Image(systemName: phase == .done ? "checkmark" : "mic.fill")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(.white)
        }
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in if phase == .waiting { startListening() } }
                .onEnded { _ in if phase == .listening { stopListening() } }
        )
        .allowsHitTesting(phase == .waiting || phase == .listening)
    }

    private var demoCaption: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 7) {
                    Text(model.platform?.displayName ?? "Instagram")
                        .font(AppFont.caption(12))
                        .foregroundStyle(AppColor.coral)
                    Text("· example")
                        .font(AppFont.caption(12))
                        .foregroundStyle(AppColor.inkFaint)
                }

                Text(exampleCaption)
                    .font(AppFont.body(16))
                    .foregroundStyle(AppColor.ink)
                    .lineSpacing(4)
            }
        }
        .transition(.scale(scale: 0.95).combined(with: .opacity))
    }

    private var exampleCaption: String {
        let topic = model.topics.sorted().first?.lowercased() ?? "everyday life"
        switch model.platform {
        case .linkedin:
            return "Started the morning with a walk instead of my inbox.\n\nTurns out the thinking I do in those 30 minutes beats anything I get done before 9am.\n\nSmall change, big difference.\n\n#morningroutine #productivity #\(topic.replacingOccurrences(of: " ", with: ""))"
        case .twitter, .threads:
            return "morning walk before the inbox > inbox before the walk\n\nnot close, honestly ☀️"
        case .tiktok:
            return "POV: you swapped doomscrolling for a 30-min walk and your whole day fixed itself ☀️👟\n\n#morningroutine #walkwithme #dailyhabits #fyp"
        case .whatsapp, .iosMessages:
            return "Just got back from the best morning walk ☀️ Should've started doing this ages ago!"
        default:
            return "Best decision I made today happened before 8am ☀️\n\nJust a walk. No podcast, no phone. Turns out my head clears up when I stop filling it.\n\nSmall habit, huge difference.\n\n#morningwalk #\(topic.replacingOccurrences(of: " ", with: "")) #slowliving #dailyhabits"
        }
    }

    private func startListening() {
        HapticManager.shared.recording()
        withAnimation { phase = .listening }
        heldSeconds = 0
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            heldSeconds += 0.05
        }
    }

    private func stopListening() {
        timer?.invalidate()
        timer = nil
        HapticManager.shared.lightImpact()
        withAnimation { phase = .writing }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) { phase = .done }
            HapticManager.shared.success()
        }
    }
}

// MARK: - Screen 17 · Celebration

/// The emotional peak. The review prompt fires from here.
struct OnboardingCelebrationStep: View {
    let name: String
    let onContinue: () -> Void

    @State private var popped = false

    var body: some View {
        StoryScreen(cta: "Thanks!", action: onContinue) {
            VStack(spacing: 20) {
                Spacer()

                Text("🎉")
                    .font(.system(size: 76))
                    .scaleEffect(popped ? 1 : 0.4)
                    .animation(.spring(response: 0.5, dampingFraction: 0.55), value: popped)

                Text("You just made your\nfirst caption, \(name).")
                    .font(AppFont.display(30))
                    .foregroundStyle(AppColor.ink)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Text("That took about ten seconds.\nImagine the next hundred.")
                    .font(AppFont.body(17))
                    .foregroundStyle(AppColor.inkSoft)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)

                Spacer()
                Spacer()
            }
        }
        .onAppear {
            popped = true
            HapticManager.shared.success()
        }
    }
}

// MARK: - Screen 18 · Transition

/// Nothing is actually computed here. The pause signals that something was
/// tailored, which makes the summary that follows land as personal.
struct OnboardingLoadingStep: View {
    let name: String
    let onContinue: () -> Void

    @State private var progress: Double = 0
    @State private var messageIndex = 0

    private let messages = [
        "Saving your answers…",
        "Matching your topics…",
        "Tuning your caption style…",
        "Almost there…"
    ]

    var body: some View {
        VStack(spacing: 26) {
            Spacer()

            ZStack {
                Circle()
                    .stroke(AppColor.hairline, lineWidth: 8)
                    .frame(width: 116, height: 116)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(AppColor.heroGradient,
                            style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 116, height: 116)
                    .rotationEffect(.degrees(-90))

                Text("\(Int(progress * 100))%")
                    .font(AppFont.title(21))
                    .foregroundStyle(AppColor.ink)
                    .monospacedDigit()
            }

            Text("Setting things up for you, \(name)")
                .font(AppFont.headline(18))
                .foregroundStyle(AppColor.ink)

            Text(messages[min(messageIndex, messages.count - 1)])
                .font(AppFont.body(15))
                .foregroundStyle(AppColor.inkSoft)
                .transition(.opacity)
                .id(messageIndex)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, Metric.gutter)
        .onAppear(perform: run)
    }

    private func run() {
        Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { timer in
            withAnimation(.linear(duration: 0.03)) { progress = min(progress + 0.008, 1) }
            withAnimation { messageIndex = Int(progress * Double(messages.count)) }

            if progress >= 1 {
                timer.invalidate()
                HapticManager.shared.success()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onContinue() }
            }
        }
    }
}

// MARK: - Screen 19 · Personalized summary

struct OnboardingSummaryStep: View {
    @ObservedObject var model: OnboardingModel
    let onContinue: () -> Void

    var body: some View {
        StoryScreen(cta: "Looks right", action: onContinue) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Your setup")
                        .font(AppFont.display(30))
                        .foregroundStyle(AppColor.ink)
                        .padding(.top, 14)

                    Text("Built from your answers, \(model.firstName).")
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.inkSoft)

                    summaryCard(
                        icon: "clock.badge.xmark",
                        label: "Today",
                        value: "\(model.hoursPerYear) hours a year on captions",
                        tint: AppColor.inkSoft
                    )

                    summaryCard(
                        icon: "bolt.fill",
                        label: "With Voice to Caption",
                        value: "About \(model.hoursSaved) of those hours back",
                        tint: AppColor.mint
                    )

                    summaryCard(
                        icon: "target",
                        label: "Your goal",
                        value: model.goal ?? "Post more often",
                        tint: AppColor.coral
                    )

                    if let platform = model.platform {
                        summaryCard(
                            icon: "star.fill",
                            label: "Starting with",
                            value: platform.displayName,
                            tint: AppColor.sky
                        )
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 16)
            }
        }
    }

    private func summaryCard(icon: String, label: String, value: String, tint: Color) -> some View {
        Card(padding: 16) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 38, height: 38)
                    .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))

                VStack(alignment: .leading, spacing: 3) {
                    Text(label)
                        .font(AppFont.caption(12))
                        .foregroundStyle(AppColor.inkFaint)
                    Text(value)
                        .font(AppFont.headline(16))
                        .foregroundStyle(AppColor.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)
            }
        }
    }
}

// MARK: - Screen 22 · Notifications

/// Framed rather than dumped. A bare system prompt gets declined; explaining
/// what the notification is for first does not.
struct OnboardingNotificationsStep: View {
    let onContinue: () -> Void
    @State private var appeared = false

    var body: some View {
        StoryScreen(cta: "Turn on reminders", action: request) {
            VStack(alignment: .leading, spacing: 20) {
                Spacer()

                Text("🔔").font(.system(size: 54))

                Text("One nudge a day.\nThat's it.")
                    .font(AppFont.display(32))
                    .foregroundStyle(AppColor.ink)
                    .lineSpacing(4)

                VStack(alignment: .leading, spacing: 12) {
                    bullet("A reminder when it's your usual posting time")
                    bullet("A heads-up before any trial ends — never a surprise charge")
                }

                Text("No spam. Turn it off any time in Settings.")
                    .font(AppFont.caption(13))
                    .foregroundStyle(AppColor.inkFaint)

                Spacer()

                Button("Not now") { onContinue() }
                    .font(AppFont.label(15))
                    .foregroundStyle(AppColor.inkSoft)
                    .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .opacity(appeared ? 1 : 0)
            .animation(.easeIn(duration: 0.6), value: appeared)
        }
        .onAppear { appeared = true }
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 15))
                .foregroundStyle(AppColor.mint)
            Text(text)
                .font(AppFont.body(16))
                .foregroundStyle(AppColor.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func request() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in
                DispatchQueue.main.async { onContinue() }
            }
    }
}

// MARK: - Screen 23 · Final snapshot

/// The last thing before the paywall is about them, not about us.
struct OnboardingSnapshotStep: View {
    @ObservedObject var model: OnboardingModel
    let onFinish: () -> Void

    var body: some View {
        StoryScreen(cta: "Let's go", action: onFinish) {
            VStack(spacing: 22) {
                Spacer()

                Text("🚀").font(.system(size: 60))

                Text("Ready, \(model.firstName)?")
                    .font(AppFont.display(34))
                    .foregroundStyle(AppColor.ink)

                VStack(spacing: 10) {
                    Text("From \(model.hoursPerYear) hours a year")
                        .font(AppFont.body(17))
                        .foregroundStyle(AppColor.inkSoft)
                        .strikethrough(true, color: AppColor.inkFaint)

                    Image(systemName: "arrow.down")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(AppColor.coral)

                    Text("To about 30 seconds a post")
                        .font(AppFont.title(20))
                        .foregroundStyle(AppColor.coral)
                }
                .padding(.vertical, 22)
                .frame(maxWidth: .infinity)
                .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Metric.cardRadius))
                .overlay(RoundedRectangle(cornerRadius: Metric.cardRadius)
                    .stroke(AppColor.hairline, lineWidth: 1))

                Spacer()
                Spacer()
            }
        }
    }
}

// MARK: - Screen 4 · What it writes

/// The app is no longer captions-only. This screen says so early, because
/// someone who only ever writes work email would otherwise bounce off an
/// onboarding that talks purely about Instagram.
struct OnboardingWhatItWritesStep: View {
    let onContinue: () -> Void

    @State private var shown = 0

    private let kinds: [(String, String, String, [SocialMediaPlatform])] = [
        ("Social captions", "Hashtags, emoji and the right voice for each app.", "sparkles",
         [.instagram, .tiktok, .facebook, .twitter, .threads, .reddit]),
        ("Messages", "Short, human, no corporate stiffness.", "bubble.left.and.bubble.right.fill",
         [.whatsapp, .iosMessages]),
        ("Emails and work", "Subject line written for you, body ready to send.", "envelope.fill",
         [.email, .linkedin, .slack, .microsoftTeams]),
        ("Listings and shops", "Describe it once, sell it in every country you ship to.", "tag.fill",
         [.productListing, .pinterest, .googleBusiness])
    ]

    var body: some View {
        StoryScreen(cta: "Nice", action: onContinue) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Not just captions.")
                        .font(AppFont.display(31))
                        .foregroundStyle(AppColor.ink)
                        .padding(.top, 14)

                    Text("Talk once. We'll write it for wherever it's going — \(SocialMediaPlatform.allCases.count) places in all.")
                        .font(AppFont.body(16))
                        .foregroundStyle(AppColor.inkSoft)
                        .lineSpacing(3)

                    ForEach(Array(kinds.enumerated()), id: \.offset) { index, kind in
                        kindCard(icon: kind.2, title: kind.0, detail: kind.1, platforms: kind.3)
                            .opacity(index < shown ? 1 : 0)
                            .offset(y: index < shown ? 0 : 16)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: shown)
                    }
                }
                .padding(.top, 4)
                .padding(.bottom, 16)
            }
        }
        .onAppear {
            for index in 1...kinds.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.28) {
                    shown = index
                    HapticManager.shared.lightImpact()
                }
            }
        }
    }

    private func kindCard(icon: String, title: String, detail: String,
                          platforms: [SocialMediaPlatform]) -> some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 11) {
                HStack(spacing: 11) {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 34, height: 34)
                        .background(AppColor.heroGradient, in: RoundedRectangle(cornerRadius: 10))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(AppFont.headline(16))
                            .foregroundStyle(AppColor.ink)
                        Text(detail)
                            .font(AppFont.body(13))
                            .foregroundStyle(AppColor.inkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                HStack(spacing: 7) {
                    ForEach(platforms) { platform in
                        SocialMediaIconView(platform: platform, size: 25)
                    }
                    Spacer(minLength: 0)
                }
            }
        }
    }
}

// MARK: - Screen 21 · Everything you get

/// The value stack, placed just before the commitment and paywall. Each line is
/// a feature that actually ships — nothing aspirational.
struct OnboardingFeatureShowcaseStep: View {
    let onContinue: () -> Void

    @State private var shown = 0

    private let features: [(String, String, String)] = [
        ("globe",                "Speak any language",   "99+ languages, detected automatically."),
        ("square.grid.2x2.fill", "\(SocialMediaPlatform.allCases.count) destinations",
         "Instagram, TikTok, X, LinkedIn, YouTube, email and more."),
        ("slider.horizontal.3",  "Pick the tone",        "Funny, professional, story, hook — your call."),
        ("pencil",               "Edit anything",        "Change a word before you send it. Right there."),
        ("arrow.clockwise",      "Don't like it?",       "One tap writes you a completely different one."),
        ("square.stack.fill",    "Everything's saved",   "Every caption kept, favourites pinned."),
        ("square.and.arrow.up",  "Copy, share or jump",  "Opens straight into the app you're posting to."),
        ("moon.stars.fill",      "Light and dark",       "Looks right whenever you're using it."),
        ("lock.fill",            "No account needed",    "No sign-up, no recordings kept.")
    ]

    var body: some View {
        StoryScreen(cta: "Got it", action: onContinue) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Here's everything\nyou get.")
                        .font(AppFont.display(30))
                        .foregroundStyle(AppColor.ink)
                        .lineSpacing(3)
                        .padding(.top, 12)

                    VStack(spacing: 9) {
                        ForEach(Array(features.enumerated()), id: \.offset) { index, feature in
                            featureRow(icon: feature.0, title: feature.1, detail: feature.2)
                                .opacity(index < shown ? 1 : 0)
                                .offset(x: index < shown ? 0 : -14)
                                .animation(.spring(response: 0.42, dampingFraction: 0.85), value: shown)
                        }
                    }
                }
                .padding(.bottom, 16)
            }
        }
        .onAppear {
            for index in 1...features.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.16) {
                    shown = index
                }
            }
        }
    }

    private func featureRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColor.coral)
                .frame(width: 32, height: 32)
                .background(AppColor.coral.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFont.headline(15))
                    .foregroundStyle(AppColor.ink)
                Text(detail)
                    .font(AppFont.body(13))
                    .foregroundStyle(AppColor.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.surface, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppColor.hairline, lineWidth: 1))
    }
}

// MARK: - Screen 21 · A day with the app

/// Abstract benefits ("save time!") don't convert. Concrete moments do — the
/// user recognises their own day and pictures themselves using it, which is a
/// different mental act from agreeing with a claim.
struct OnboardingDailyLifeStep: View {
    @ObservedObject var model: OnboardingModel
    let onContinue: () -> Void

    @State private var shown = 0

    private var name: String { model.firstName }

    /// Written for whoever they said they were. A shop owner's day and a
    /// creator's day are not the same day.
    private var moments: [(String, String, String, String)] {
        model.persona?.moments ?? OnboardingPersona.personal.moments
    }

    var body: some View {
        StoryScreen(cta: "That'd be useful", action: onContinue) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("A normal day,\nwith the app.")
                        .font(AppFont.display(29))
                        .foregroundStyle(AppColor.ink)
                        .lineSpacing(3)
                        .padding(.top, 12)

                    Text(name.isEmpty
                         ? "Thirty seconds at a time, in the gaps you already have."
                         : "Thirty seconds at a time, \(name) — in the gaps you already have.")
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.inkSoft)
                        .padding(.bottom, 4)

                    ForEach(Array(moments.enumerated()), id: \.offset) { index, moment in
                        momentRow(time: moment.0, icon: moment.1, title: moment.2, detail: moment.3)
                            .opacity(index < shown ? 1 : 0)
                            .offset(y: index < shown ? 0 : 14)
                            .animation(.spring(response: 0.45, dampingFraction: 0.85), value: shown)
                    }
                }
                .padding(.bottom, 16)
            }
        }
        .onAppear {
            for index in 1...moments.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.22) {
                    shown = index
                    HapticManager.shared.lightImpact()
                }
            }
        }
    }

    private func momentRow(time: String, icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 13) {
            VStack(spacing: 6) {
                Text(time)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(AppColor.coral)
                    .monospacedDigit()

                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 30, height: 30)
                    .background(AppColor.heroGradient, in: Circle())
            }
            .frame(width: 46)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(AppFont.headline(15))
                    .foregroundStyle(AppColor.ink)
                Text(detail)
                    .font(AppFont.body(14))
                    .foregroundStyle(AppColor.inkSoft)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 2)

            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.surface, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColor.hairline, lineWidth: 1))
    }
}

// MARK: - Screen 22 · The advantages, side by side

/// The contrast screen. Each row is a specific thing that changes, not a
/// feature — the left column is the day they described to us, the right is the
/// same day afterwards.
struct OnboardingAdvantagesStep: View {
    let onContinue: () -> Void

    @State private var shown = 0

    private let rows: [(String, String)] = [
        ("Stare at the caption box for twenty minutes", "Talk for ten seconds"),
        ("Post something you don't really like",        "Pick the tone, change a word, done"),
        ("Put the email off until tomorrow",            "Subject line written, body ready"),
        ("Give up and don't post at all",               "Actually post"),
        ("Sound the same on every app",                 "Fits wherever it's going")
    ]

    var body: some View {
        StoryScreen(cta: "I'm in", action: onContinue) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("What changes.")
                        .font(AppFont.display(30))
                        .foregroundStyle(AppColor.ink)
                        .padding(.top, 12)

                    HStack(spacing: 10) {
                        Text("BEFORE")
                            .font(AppFont.caption(11))
                            .foregroundStyle(AppColor.inkFaint)
                            .tracking(0.9)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Text("AFTER")
                            .font(AppFont.caption(11))
                            .foregroundStyle(AppColor.coral)
                            .tracking(0.9)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                        HStack(alignment: .top, spacing: 10) {
                            comparisonCell(text: row.0, isAfter: false)
                            comparisonCell(text: row.1, isAfter: true)
                        }
                        .opacity(index < shown ? 1 : 0)
                        .offset(y: index < shown ? 0 : 12)
                        .animation(.spring(response: 0.42, dampingFraction: 0.85), value: shown)
                    }
                }
                .padding(.bottom, 16)
            }
        }
        .onAppear {
            for index in 1...rows.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.18) {
                    shown = index
                }
            }
        }
    }

    private func comparisonCell(text: String, isAfter: Bool) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: isAfter ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 13))
                .foregroundStyle(isAfter ? AppColor.mint : AppColor.inkFaint.opacity(0.7))
                .padding(.top, 1)

            Text(text)
                .font(AppFont.body(13))
                .foregroundStyle(isAfter ? AppColor.ink : AppColor.inkSoft)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(
            isAfter ? AppColor.coral.opacity(0.09) : AppColor.surfaceAlt.opacity(0.6),
            in: RoundedRectangle(cornerRadius: 13)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 13)
                .stroke(isAfter ? AppColor.coral.opacity(0.25) : AppColor.hairline, lineWidth: 1)
        )
    }
}

// MARK: - Screen 5 · Who this is for

/// Four quite different people use this app for four different reasons. Showing
/// the range early means someone who isn't a creator — the shop owner, the
/// person for whom typing hurts — recognises themselves instead of assuming
/// this is an influencer tool and closing it.
struct OnboardingWhoItsForStep: View {
    let onContinue: () -> Void

    @State private var shown = 0

    private let audiences: [(String, String, String)] = [
        ("🎬", "Creators",
         "Post more often without losing hours to the caption box — and reach people who don't speak your language."),
        ("🛍️", "Small businesses",
         "Describe a product once, then sell it in every country you ship to."),
        ("♿️", "Anyone who finds typing hard",
         "Vision, dexterity, or just hating tiny keyboards. Holding a button and talking is the whole thing."),
        ("💬", "People with better things to do",
         "You knew what you wanted to say twenty minutes ago. Say it and move on.")
    ]

    var body: some View {
        StoryScreen(cta: "Makes sense", action: onContinue) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Who uses this?")
                        .font(AppFont.display(30))
                        .foregroundStyle(AppColor.ink)
                        .padding(.top, 12)

                    Text("Different people, same problem: the talking is easy, the typing isn't.")
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.inkSoft)
                        .lineSpacing(2)
                        .padding(.bottom, 2)

                    ForEach(Array(audiences.enumerated()), id: \.offset) { index, audience in
                        HStack(alignment: .top, spacing: 13) {
                            Text(audience.0).font(.system(size: 26))

                            VStack(alignment: .leading, spacing: 3) {
                                Text(audience.1)
                                    .font(AppFont.headline(16))
                                    .foregroundStyle(AppColor.ink)
                                Text(audience.2)
                                    .font(AppFont.body(14))
                                    .foregroundStyle(AppColor.inkSoft)
                                    .lineSpacing(2)
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            Spacer(minLength: 0)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppColor.surface, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColor.hairline, lineWidth: 1))
                        .opacity(index < shown ? 1 : 0)
                        .offset(y: index < shown ? 0 : 14)
                        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: shown)
                    }
                }
                .padding(.bottom, 16)
            }
        }
        .onAppear {
            for index in 1...audiences.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.2) {
                    shown = index
                    HapticManager.shared.lightImpact()
                }
            }
        }
    }
}
