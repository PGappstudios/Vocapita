import SwiftUI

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

    @State private var generatedCaption = ""
    @State private var isGenerating = false
    @State private var errorMessage: String?
    @State private var selectedTone: CaptionTone = .auto
    @State private var showingShareSheet = false
    @State private var didCopy = false
    @FocusState private var isEditing: Bool

    private let chatGPTService = ChatGPTService.shared
    private let socialMediaManager = SocialMediaManager.shared

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    toneStrip

                    if isGenerating {
                        generatingView
                    } else if let errorMessage {
                        errorView(errorMessage)
                    } else {
                        captionEditor
                    }

                    if !generatedCaption.isEmpty && !isGenerating {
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
            .task { if generatedCaption.isEmpty { generate() } }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(items: [generatedCaption])
            }
        }
    }

    // MARK: - Tone

    private var toneStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(CaptionTone.allCases) { tone in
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
            Text("Writing your caption…")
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
                HStack {
                    Text("Tap to edit")
                        .font(AppFont.caption(12))
                        .foregroundStyle(AppColor.inkFaint)

                    Spacer()

                    Text("\(generatedCaption.count)/\(platform.characterLimit)")
                        .font(AppFont.caption(12))
                        .foregroundStyle(isOverLimit ? AppColor.coral : AppColor.inkFaint)
                }

                // Editable in place — no separate "edit mode" to discover.
                TextEditor(text: $generatedCaption)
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
                .padding(.top, 2)
            }
            .padding(.horizontal, Metric.gutter)
            .padding(.top, 4)
        }
    }

    private var isOverLimit: Bool { generatedCaption.count > platform.characterLimit }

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
                let caption = try await chatGPTService.generateCaption(
                    from: transcribedText,
                    for: platform,
                    tone: selectedTone,
                    topics: appState.userTopics
                )

                await MainActor.run {
                    self.generatedCaption = caption
                    self.isGenerating = false

                    // Consume a free credit only on success, so a network error
                    // never silently burns one of the three free tries.
                    appState.consumeFreeGeneration()
                    appState.recordSuccessfulGeneration()
                    HapticManager.shared.success()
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
        UIPasteboard.general.string = generatedCaption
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
