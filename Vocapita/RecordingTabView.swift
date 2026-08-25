import SwiftUI

/// The home screen: one big button, and whatever you said.
struct RecordingTabView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var voiceRecorder = VoiceRecorderManager()

    @State private var recordingTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var showingPlatformPicker = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        greeting
                        recordButton.padding(.top, 34)
                        statusLine.padding(.top, 22)
                        transcriptCard.padding(.top, 30)

                        if hasTranscript {
                            captionButton.padding(.top, 18)
                        }
                    }
                    .padding(.horizontal, Metric.gutter)
                    .padding(.bottom, 28)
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
    }

    private var statusLine: some View {
        Group {
            if voiceRecorder.isRecording {
                Text(formatTime(recordingTime))
                    .font(.system(size: 34, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppColor.coral)
                    .monospacedDigit()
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

                    Text(voiceRecorder.transcription)
                        .font(AppFont.body(17))
                        .foregroundStyle(AppColor.ink)
                        .lineSpacing(4)
                        .textSelection(.enabled)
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

        HapticManager.shared.recording()
        timer?.invalidate()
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
