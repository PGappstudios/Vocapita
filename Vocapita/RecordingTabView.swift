import SwiftUI

/// The home screen: one big button, and whatever you said.
struct RecordingTabView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var voiceRecorder = VoiceRecorderManager()

    @State private var recordingTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var showingPlatformPicker = false
    @State private var levels: [CGFloat] = []
    @State private var showingVoiceConsent = false
    @AppStorage(VoiceConsentView.storageKey) private var hasVoiceConsent = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                // Reading order top to bottom, reach order bottom to top: what
                // you said sits up where you read it, and the button you press
                // sits down where your thumb already is. It used to be the other
                // way round, which put the most-tapped control in the hardest
                // place to reach one-handed.
                VStack(spacing: 0) {
                    greeting

                    // Capped rather than fixed: gives ground on a small screen
                    // instead of pushing the button off the bottom.
                    transcriptCard
                        .padding(.top, 18)
                        .frame(minHeight: 118, maxHeight: 206)

                    statusLine
                        .padding(.top, 26)

                    recordButton
                        .padding(.top, 14)

                    if hasTranscript {
                        captionButton
                            .padding(.top, 20)
                    }

                    // All the slack sits below the button, so the button stays
                    // tucked under the card where the thumb lands — rather than
                    // drifting to the bottom edge on a tall phone.
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, Metric.gutter)
                .padding(.bottom, 12)
                .sheet(isPresented: $showingVoiceConsent) {
                    VoiceConsentView(
                        onAgree: {
                            hasVoiceConsent = true
                            showingVoiceConsent = false
                        },
                        onDecline: { showingVoiceConsent = false }
                    )
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !appState.isSubscriber { creditsPill }
                }
            }
            .sheet(isPresented: $showingPlatformPicker) {
                SocialMediaSelectionView(transcribedText: voiceRecorder.transcription)
                    .environmentObject(appState)
            }
            .onAppear { voiceRecorder.appState = appState }
            .onChange(of: voiceRecorder.recordingLevel) { _, level in
                guard voiceRecorder.isRecording else { return }
                // Raw power is bunched down at the bottom of the range, so lift
                // it with a root curve — otherwise normal speech barely moves
                // the bars and the whole thing looks broken.
                let shaped = CGFloat(pow(Double(level), 0.45))
                levels.append(min(max(shaped, 0.04), 1))
                if levels.count > LiveWaveform.barCount { levels.removeFirst() }
            }
            .onDisappear {
                timer?.invalidate()
                timer = nil
            }
        }
    }

    private var hasTranscript: Bool {
        !voiceRecorder.transcription.isEmpty && !voiceRecorder.isTranscribing
    }

    // MARK: - Pieces

    private var greeting: some View {
        VStack(spacing: 6) {
            Text(appState.userName.isEmpty ? "What's on your mind?" : "Hey \(appState.userName) 👋")
                .font(AppFont.display(28))
                .foregroundStyle(AppColor.ink)
                .multilineTextAlignment(.center)

            Text("Hold the button and just talk.")
                .font(AppFont.body(16))
                .foregroundStyle(AppColor.inkSoft)
        }
        .padding(.top, 6)
    }

    private var creditsPill: some View {
        Button {
            appState.presentPaywall(trigger: .userTapped)
        } label: {
            HStack(spacing: 5) {
                Image(systemName: "bolt.fill").font(.system(size: 11, weight: .bold))
                Text("\(appState.remainingFreeGenerations) left").font(AppFont.caption(13))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .background(AppColor.heroGradient, in: Capsule())
        }
        .accessibilityLabel("\(appState.remainingFreeGenerations) free captions left. Opens subscription options.")
    }

    /// Press and hold, like a voice note. v1.0 used tap-to-start / tap-to-stop,
    /// which routinely leaves people recording silence because they walked away
    /// thinking they'd stopped.
    private var recordButton: some View {
        ZStack {
            if voiceRecorder.isRecording {
                ForEach(0..<3, id: \.self) { ring in
                    Circle()
                        .stroke(AppColor.coral.opacity(0.25), lineWidth: 2)
                        .frame(width: 150 + CGFloat(ring) * 30)
                }
            }

            Circle()
                .fill(voiceRecorder.isRecording
                      ? AnyShapeStyle(AppColor.coral)
                      : AnyShapeStyle(AppColor.heroGradient))
                .frame(width: 140, height: 140)
                .shadow(color: AppColor.coral.opacity(0.4), radius: 26, y: 10)
                .scaleEffect(voiceRecorder.isRecording ? 1.06 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.6),
                           value: voiceRecorder.isRecording)

            Image(systemName: "mic.fill")
                .font(.system(size: 50, weight: .medium))
                .foregroundStyle(.white)
        }
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !voiceRecorder.isRecording && !voiceRecorder.isTranscribing { begin() }
                }
                .onEnded { _ in
                    if voiceRecorder.isRecording { end() }
                }
        )
        .disabled(voiceRecorder.isTranscribing)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(voiceRecorder.isRecording ? "Recording. Release to stop." : "Record")
        .accessibilityHint("Touch and hold, then speak. Let go when you are done.")
    }

    private var statusLine: some View {
        Group {
            if voiceRecorder.isRecording {
                VStack(spacing: 14) {
                    LiveWaveform(levels: levels)
                        .frame(height: 46)

                    Text(formatTime(recordingTime))
                        .font(.system(size: 30, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppColor.coral)
                        .monospacedDigit()
                }
            } else if voiceRecorder.isTranscribing {
                Text("Listening back…")
                    .font(AppFont.headline(16))
                    .foregroundStyle(AppColor.inkSoft)
            } else {
                Text("Hold to record")
                    .font(AppFont.label(15))
                    .foregroundStyle(AppColor.inkFaint)
            }
        }
    }

    private var transcriptCard: some View {
        Card {
            if let error = voiceRecorder.errorMessage {
                VStack(spacing: 10) {
                    Text("😕").font(.system(size: 34))
                    Text(error)
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.inkSoft)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 22)

            } else if voiceRecorder.isTranscribing {
                HStack(spacing: 10) {
                    ProgressView().tint(AppColor.coral)
                    Text("Turning that into words…")
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.inkSoft)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 26)

            } else if hasTranscript {
                VStack(alignment: .leading, spacing: 8) {
                    Text("YOU SAID")
                        .font(AppFont.caption(11))
                        .foregroundStyle(AppColor.inkFaint)
                        .tracking(0.8)

                    ScrollView(showsIndicators: false) {
                        Text(voiceRecorder.transcription)
                            .font(AppFont.body(17))
                            .foregroundStyle(AppColor.ink)
                            .lineSpacing(4)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxHeight: 210)
                }

            } else {
                VStack(spacing: 10) {
                    Image(systemName: "waveform")
                        .font(.system(size: 32))
                        .foregroundStyle(AppColor.inkFaint.opacity(0.5))
                    Text("Whatever you say shows up here")
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.inkFaint)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 26)
            }
        }
    }

    private var captionButton: some View {
        PrimaryButton(title: "Make my caption", icon: "sparkles") {
            showingPlatformPicker = true
        }
    }

    // MARK: - Recording

    private func begin() {
        // Out of free credits -> paywall. v1.0 showed a dead-end alert
        // ("try again tomorrow") which sold nothing and just lost the user.
        guard appState.canGenerate() else {
            appState.presentPaywall(trigger: .outOfCredits)
            return
        }

        // Nothing is recorded or sent until the user has agreed (Apple 5.1.2(i)).
        guard hasVoiceConsent else {
            showingVoiceConsent = true
            return
        }

        HapticManager.shared.recording()
        timer?.invalidate()
        levels = []
        voiceRecorder.startRecording()
        recordingTime = 0
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            recordingTime += 1
        }
    }

    private func end() {
        HapticManager.shared.lightImpact()
        voiceRecorder.stopRecording()
        timer?.invalidate()
        timer = nil
    }

    private func formatTime(_ time: TimeInterval) -> String {
        String(format: "%01d:%02d", Int(time) / 60, Int(time) % 60)
    }
}


// MARK: - Live waveform

/// Real microphone levels, scrolling right to left.
///
/// The recorder was already metering; v1.0 just never showed it and displayed a
/// bare stopwatch instead. Seeing your own voice move the bars is the clearest
/// possible signal that the app is actually listening.
struct LiveWaveform: View {
    static let barCount = 34

    let levels: [CGFloat]

    var body: some View {
        GeometryReader { geo in
            let spacing: CGFloat = 4
            let width = (geo.size.width - spacing * CGFloat(Self.barCount - 1)) / CGFloat(Self.barCount)

            HStack(alignment: .center, spacing: spacing) {
                ForEach(0..<Self.barCount, id: \.self) { index in
                    Capsule()
                        .fill(AppColor.heroGradient)
                        .frame(width: max(width, 2), height: height(at: index, in: geo.size.height))
                        .opacity(opacity(at: index))
                }
            }
            .frame(maxHeight: .infinity, alignment: .center)
            .animation(.linear(duration: 0.05), value: levels.count)
        }
    }

    /// Bars fill from the right, so the newest sample is always at the leading
    /// edge of the sound and older ones drift left.
    private func height(at index: Int, in maxHeight: CGFloat) -> CGFloat {
        let offset = Self.barCount - levels.count
        guard index >= offset else { return 3 }
        let level = levels[index - offset]
        return max(3, level * maxHeight)
    }

    /// Older bars fade out, which reads as motion even when someone holds a
    /// steady note.
    private func opacity(at index: Int) -> Double {
        let offset = Self.barCount - levels.count
        guard index >= offset else { return 0.18 }
        let age = Double(index - offset) / Double(max(levels.count, 1))
        return 0.35 + age * 0.65
    }
}
