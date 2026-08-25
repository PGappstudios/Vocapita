import SwiftUI

/// Picks the language the finished post is written in.
struct LanguagePickerView: View {
    let selected: OutputLanguage
    let onPick: (OutputLanguage) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var search = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        if search.isEmpty {
                            explainer
                            group("MOST USED", OutputLanguage.popular)
                            group("ALL LANGUAGES", OutputLanguage.others)
                        } else if matches.isEmpty {
                            Text("No language matches \"\(search)\"")
                                .font(AppFont.body(15))
                                .foregroundStyle(AppColor.inkSoft)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.top, 40)
                        } else {
                            group("RESULTS", matches)
                        }
                    }
                    .padding(.horizontal, Metric.gutter)
                    .padding(.top, 6)
                    .padding(.bottom, 28)
                }
            }
            .navigationTitle("Post language")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $search, prompt: "Search languages")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(AppFont.headline(15))
                        .foregroundStyle(AppColor.coral)
                }
            }
        }
    }

    /// Says the quiet part out loud: you do not have to speak the language you
    /// post in. Without this line most people never realise the option exists.
    private var explainer: some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: "globe")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColor.coral)
                .padding(.top, 1)

            Text("Talk in whatever language you like. We'll write the post in the one you pick here.")
                .font(AppFont.body(14))
                .foregroundStyle(AppColor.inkSoft)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.coral.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }

    private var matches: [OutputLanguage] {
        let q = search.folding(options: .diacriticInsensitive, locale: .current).lowercased()
        return OutputLanguage.allCases.filter { language in
            let native = language.nativeName.folding(options: .diacriticInsensitive, locale: .current).lowercased()
            let english = language.promptName.lowercased()
            return native.contains(q) || english.contains(q)
        }
    }

    private func group(_ title: String, _ languages: [OutputLanguage]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppFont.caption(11))
                .foregroundStyle(AppColor.inkFaint)
                .tracking(0.9)

            VStack(spacing: 0) {
                ForEach(Array(languages.enumerated()), id: \.element.id) { index, language in
                    row(language)
                    if index < languages.count - 1 {
                        Rectangle().fill(AppColor.hairline).frame(height: 1).padding(.leading, 44)
                    }
                }
            }
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Metric.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: Metric.cardRadius).stroke(AppColor.hairline, lineWidth: 1))
        }
    }

    private func row(_ language: OutputLanguage) -> some View {
        Button {
            HapticManager.shared.lightImpact()
            onPick(language)
            dismiss()
        } label: {
            HStack(spacing: 12) {
                Text(language.flag).font(.system(size: 20))

                Text(language.nativeName)
                    .font(AppFont.body(16))
                    .foregroundStyle(AppColor.ink)

                Spacer(minLength: 0)

                if language == selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(AppColor.coral)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
