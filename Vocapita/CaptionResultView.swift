import SwiftUI
import SwiftData

/// The payoff screen.
///
/// v1.0 gave one take-it-or-leave-it caption with no tone control and no way to
/// edit it — if the wording was slightly off, the only option was to regenerate
/// and hope. Now the caption is editable in place, the tone is a one-tap change,
/// and sharing goes through the system sheet as well as copy-and-open.
struct CaptionResultView: View {
    let transcribedText: String
    let platform: SocialMediaPlatform

    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var result: GeneratedText?
    @State private var subject = ""
    @State private var body_ = ""
    @State private var isGenerating = false
    @State private var errorMessage: String?
    @State private var selectedTone: CaptionTone = .auto
    @State private var showingShareSheet = false
    @State private var showingLanguagePicker = false
    @State private var language: OutputLanguage = .auto
    @State private var backTranslation: String?
    @State private var isTranslating = false
    @State private var showingBackTranslation = false
    @State private var didCopy = false
    @FocusState private var isEditing: Bool

    private let chatGPTService = ChatGPTService.shared
    private let socialMediaManager = SocialMediaManager.shared

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    languageBar
                    toneStrip

                    if isGenerating {
                        generatingView
                    } else if let errorMessage {
                        errorView(errorMessage)
                    } else {
                        captionEditor
                    }

                    if hasResult && !isGenerating {
                        actionButtons
                    }
                }
            }
            .navigationTitle(platform.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                        .font(AppFont.label(15))
                        .foregroundStyle(AppColor.inkSoft)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if isEditing {
                        Button("Done") { isEditing = false }
                            .font(AppFont.headline(15))
                            .foregroundStyle(AppColor.coral)
                    }
                }
            }
            .task {
                if result == nil {
                    language = appState.outputLanguage
                    generate()
                }
            }
            .sheet(isPresented: $showingLanguagePicker) {
                LanguagePickerView(selected: language) { picked in
                    language = picked
                    appState.setOutputLanguage(picked)
                    generate()
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(items: [outputForCopying])
            }
        }
    }

    /// The output language sits above the tone, because it is the bigger
    /// decision: a Portuguese speaker writing for an English audience cares
    /// about this far more than whether the caption is funny or not.
    private var languageBar: some View {
        Button {
            HapticManager.shared.lightImpact()
            showingLanguagePicker = true
        } label: {
            HStack(spacing: 8) {
                Text(language.flag).font(.system(size: 15))

                Text(language == .auto ? "Same language I spoke" : "Writing in \(language.shortLabel)")
                    .font(AppFont.label(14))
                    .foregroundStyle(AppColor.ink)

                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(AppColor.inkFaint)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(AppColor.hairline, lineWidth: 1))
        }
        .buttonStyle(BouncyButtonStyle())
        .accessibilityLabel(language == .auto
            ? "Post language: same as spoken. Change it."
            : "Post language: \(language.nativeName). Change it.")
        .padding(.horizontal, Metric.gutter)
        .padding(.top, 8)
    }

    // MARK: - Tone

    private var toneStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(CaptionTone.options(for: platform.outputKind)) { tone in
                    ChoiceChip(title: tone.displayName, icon: tone.iconName,
                               isSelected: selectedTone == tone) {
                        guard selectedTone != tone else { return }
                        selectedTone = tone
                        generate()
                    }
                }
            }
            .padding(.horizontal, Metric.gutter)
            .padding(.vertical, 12)
        }
        .background(AppColor.background)
    }

    // MARK: - States

    private var generatingView: some View {
        VStack(spacing: 18) {
            Spacer()
            WritingIndicator()
            Text("Writing your \(platform.outputKind.noun)…")
                .font(AppFont.headline(17))
                .foregroundStyle(AppColor.ink)
            Text("Matching \(platform.displayName)'s style")
                .font(AppFont.body(14))
                .foregroundStyle(AppColor.inkSoft)
            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Spacer()
            Text("😕").font(.system(size: 46))
            Text(message)
                .font(AppFont.body(16))
                .foregroundStyle(AppColor.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
            PrimaryButton(title: "Try Again", icon: "arrow.clockwise") { generate() }
                .padding(.horizontal, Metric.gutter)
                .padding(.bottom, 20)
        }
    }

    private var captionEditor: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                // Email gets its own subject line. Burying a subject inside the
                // body would just make the user cut and paste it back out.
                if let titleLabel = platform.outputKind.titleLabel {
                    Text(titleLabel)
                        .font(AppFont.caption(11))
                        .foregroundStyle(AppColor.inkFaint)
                        .tracking(0.8)

                    // Vertical axis so a long title or subject wraps instead of
                    // being cut off with an ellipsis.
                    TextField(titleLabel.capitalized, text: $subject, axis: .vertical)
                        .lineLimit(1...4)
                        .font(AppFont.headline(16))
                        .foregroundStyle(AppColor.ink)
                        .padding(14)
                        .background(AppColor.surface, in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14)
                            .stroke(AppColor.hairline, lineWidth: 1))
                        .padding(.bottom, 4)
                }

                HStack {
                    Text("Tap to edit")
                        .font(AppFont.caption(12))
                        .foregroundStyle(AppColor.inkFaint)

                    Spacer()

                    Text("\(body_.count)/\(platform.characterLimit)")
                        .font(AppFont.caption(12))
                        .foregroundStyle(isOverLimit ? AppColor.coral : AppColor.inkFaint)
                }

                // Editable in place — no separate "edit mode" to discover.
                TextEditor(text: $body_)
                    .accessibilityLabel("Your \(platform.outputKind.noun), editable")
                    .font(AppFont.body(17))
                    .foregroundStyle(AppColor.ink)
                    .scrollContentBackground(.hidden)
                    .focused($isEditing)
                    .frame(minHeight: 220)
                    .padding(14)
                    .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Metric.cardRadius))
                    .overlay(
                        RoundedRectangle(cornerRadius: Metric.cardRadius)
                            .stroke(isEditing ? AppColor.coral : AppColor.hairline,
                                    lineWidth: isEditing ? 2 : 1)
                    )

                HStack(spacing: 18) {
                    Button {
                        HapticManager.shared.lightImpact()
                        generate()
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "arrow.clockwise").font(.system(size: 13, weight: .semibold))
                            Text("Write me another one").font(AppFont.label(15))
                        }
                        .foregroundStyle(AppColor.coral)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.top, 2)

                // Only offered when the post is NOT in the language they spoke.
                // Otherwise it would just repeat what they can already read.
                if language != .auto {
                    backTranslationSection
                }
            }
            .padding(.horizontal, Metric.gutter)
            .padding(.top, 4)
        }
    }

    /// The whole promise of posting in a language you don't speak falls apart
    /// if you can't check the result. This is that check.
    private var backTranslationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                HapticManager.shared.lightImpact()
                if backTranslation == nil {
                    loadBackTranslation()
                } else {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        showingBackTranslation.toggle()
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "character.book.closed")
                        .font(.system(size: 13, weight: .semibold))

                    Text(showingBackTranslation ? "Hide translation" : "What does this say?")
                        .font(AppFont.label(15))

                    if isTranslating {
                        ProgressView().scaleEffect(0.7).tint(AppColor.coral)
                    } else if backTranslation != nil {
                        Image(systemName: showingBackTranslation ? "chevron.up" : "chevron.down")
                            .font(.system(size: 10, weight: .bold))
                    }

                    Spacer(minLength: 0)
                }
                .foregroundStyle(AppColor.coral)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(AppColor.coral.opacity(0.08), in: RoundedRectangle(cornerRadius: 13))
            }
            .buttonStyle(BouncyButtonStyle())
            .disabled(isTranslating)

            if showingBackTranslation, let backTranslation {
                VStack(alignment: .leading, spacing: 7) {
                    Text("IN YOUR OWN WORDS")
                        .font(AppFont.caption(10))
                        .foregroundStyle(AppColor.inkFaint)
                        .tracking(0.9)

                    Text(backTranslation)
                        .font(AppFont.body(15))
                        .foregroundStyle(AppColor.inkSoft)
                        .lineSpacing(3)
                        .textSelection(.enabled)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppColor.surfaceAlt, in: RoundedRectangle(cornerRadius: 14))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private func loadBackTranslation() {
        isTranslating = true
        Task {
            let translated = try? await chatGPTService.backTranslate(
                outputForCopying, spokenOriginal: transcribedText
            )
            await MainActor.run {
                isTranslating = false
                guard let translated else { return }
                backTranslation = translated
                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                    showingBackTranslation = true
                }
            }
        }
    }

    private var isOverLimit: Bool { body_.count > platform.characterLimit }

    private var hasResult: Bool { result != nil }

    /// Email copies as subject + body together, so one paste fills the whole draft.
    private var outputForCopying: String {
        platform.outputKind.titleLabel != nil && !subject.isEmpty
            ? "\(subject)\n\n\(body_)"
            : body_
    }

    // MARK: - Actions

    private var actionButtons: some View {
        VStack(spacing: 10) {
            PrimaryButton(title: didCopy ? "Copied!" : "Copy & Open \(platform.displayName)",
                          icon: didCopy ? "checkmark" : "arrow.up.right") {
                copyAndOpen()
            }

            SecondaryButton(title: "Share", icon: "square.and.arrow.up") {
                showingShareSheet = true
            }
        }
        .padding(.horizontal, Metric.gutter)
        .padding(.top, 12)
        .padding(.bottom, 10)
    }

    private func generate() {
        isGenerating = true
        errorMessage = nil
        isEditing = false

        Task {
            do {
                let generated = try await chatGPTService.generate(
                    from: transcribedText,
                    for: platform,
                    tone: selectedTone,
                    topics: appState.userTopics,
                    language: language
                )

                await MainActor.run {
                    self.result = generated
                    self.subject = generated.subject ?? ""
                    self.body_ = generated.body
                    self.isGenerating = false
                    self.backTranslation = nil
                    self.showingBackTranslation = false

                    // Consume a free credit only on success, so a network error
                    // never silently burns one of the free tries.
                    appState.consumeFreeGeneration()
                    appState.recordSuccessfulGeneration()
                    HapticManager.shared.success()

                    context.insert(SavedCaption(text: generated.combined,
                                                transcript: transcribedText,
                                                platform: platform,
                                                tone: selectedTone))
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isGenerating = false
                }
            }
        }
    }

    private func copyAndOpen() {
        UIPasteboard.general.string = outputForCopying
        HapticManager.shared.success()

        withAnimation(.spring(response: 0.3)) { didCopy = true }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            socialMediaManager.openApp(for: platform)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation { didCopy = false }
        }
    }
}

// MARK: - Writing indicator

/// Three dots that ripple while the caption is being written. Gives the wait a
/// personality instead of a bare spinner.
private struct WritingIndicator: View {
    @State private var phase = 0

    var body: some View {
        HStack(spacing: 9) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(AppColor.heroGradient)
                    .frame(width: 13, height: 13)
                    .scaleEffect(phase == index ? 1.35 : 0.75)
                    .opacity(phase == index ? 1 : 0.4)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.45).repeatForever()) { phase = 0 }
            Timer.scheduledTimer(withTimeInterval: 0.35, repeats: true) { _ in
                withAnimation(.easeInOut(duration: 0.3)) { phase = (phase + 1) % 3 }
            }
        }
    }
}

// MARK: - Share sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
