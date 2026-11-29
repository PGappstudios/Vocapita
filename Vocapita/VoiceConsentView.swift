import SwiftUI

/// Shown once, before the first recording. Apple 5.1.2(i): the app must say that
/// personal data goes to a third party AI, name it, and get permission first.
/// Nothing is recorded or sent until "I agree" is tapped.
struct VoiceConsentView: View {
    static let storageKey = "hasConsentedToOpenAIProcessing"

    let onAgree: () -> Void
    let onDecline: () -> Void

    var body: some View {
        ZStack {
            AppColor.background.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("🎙️").font(.system(size: 48))

                        Text("Before your first recording")
                            .font(AppFont.display(28))
                            .foregroundStyle(AppColor.ink)
                            .fixedSize(horizontal: false, vertical: true)

                        Text("This app uses OpenAI, an outside AI company, to do its work. Your voice is sent there, so we need your OK first.")
                            .font(AppFont.body(16))
                            .foregroundStyle(AppColor.inkSoft)
                            .fixedSize(horizontal: false, vertical: true)

                        Card {
                            VStack(alignment: .leading, spacing: 12) {
                                bullet("waveform", "Your voice recording goes through our server to OpenAI, which turns it into text.")
                                bullet("text.bubble", "That text and your choices, like tone and topics, go to OpenAI to write and translate your captions, messages and emails.")
                                bullet("trash", "We don't keep your audio. The recording is deleted from your phone once it has been processed.")
                            }
                        }

                        Link("Read the Privacy Policy", destination: AppLinks.privacy)
                            .font(AppFont.label(14))
                            .foregroundStyle(AppColor.coral)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Metric.gutter)
                    .padding(.top, 28)
                    .padding(.bottom, 16)
                }

                VStack(spacing: 10) {
                    PrimaryButton(title: "I agree", action: onAgree)
                    SecondaryButton(title: "Not now", action: onDecline)
                }
                .padding(.horizontal, Metric.gutter)
                .padding(.bottom, 14)
            }
        }
    }

    private func bullet(_ icon: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColor.coral)
                .frame(width: 22)
            Text(text)
                .font(AppFont.body(15))
                .foregroundStyle(AppColor.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
