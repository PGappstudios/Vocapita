import SwiftUI
import SwiftData

/// Everything the user has made, newest first, with favourites pinned.
struct HistoryView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedCaption.createdAt, order: .reverse) private var captions: [SavedCaption]

    @State private var showFavoritesOnly = false
    @State private var copiedID: PersistentIdentifier?

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                if visible.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .navigationTitle("Your captions")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !captions.isEmpty {
                        Button {
                            HapticManager.shared.lightImpact()
                            withAnimation { showFavoritesOnly.toggle() }
                        } label: {
                            Image(systemName: showFavoritesOnly ? "heart.fill" : "heart")
                                .foregroundStyle(AppColor.coral)
                        }
                    }
                }
            }
        }
    }

    private var visible: [SavedCaption] {
        let base = showFavoritesOnly ? captions.filter(\.isFavorite) : captions
        // Favourites float to the top; everything else stays newest-first.
        return base.sorted { lhs, rhs in
            if lhs.isFavorite != rhs.isFavorite { return lhs.isFavorite }
            return lhs.createdAt > rhs.createdAt
        }
    }

    private var list: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 12) {
                ForEach(visible) { caption in
                    CaptionRow(
                        caption: caption,
                        justCopied: copiedID == caption.persistentModelID,
                        onCopy: { copy(caption) },
                        onFavorite: { toggleFavorite(caption) },
                        onDelete: { delete(caption) }
                    )
                }
            }
            .padding(.horizontal, Metric.gutter)
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Text(showFavoritesOnly ? "💛" : "🎙️").font(.system(size: 50))

            Text(showFavoritesOnly ? "No favourites yet" : "Nothing here yet")
                .font(AppFont.title(21))
                .foregroundStyle(AppColor.ink)

            Text(showFavoritesOnly
                 ? "Tap the heart on a caption to keep it here."
                 : "Every caption you make gets saved here automatically.")
                .font(AppFont.body(15))
                .foregroundStyle(AppColor.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 44)
        }
    }

    // MARK: - Actions

    private func copy(_ caption: SavedCaption) {
        UIPasteboard.general.string = caption.text
        HapticManager.shared.copy()
        withAnimation(.spring(response: 0.3)) { copiedID = caption.persistentModelID }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation { copiedID = nil }
        }
    }

    private func toggleFavorite(_ caption: SavedCaption) {
        HapticManager.shared.lightImpact()
        withAnimation { caption.isFavorite.toggle() }
    }

    private func delete(_ caption: SavedCaption) {
        withAnimation { context.delete(caption) }
    }
}

// MARK: - Row

private struct CaptionRow: View {
    let caption: SavedCaption
    let justCopied: Bool
    let onCopy: () -> Void
    let onFavorite: () -> Void
    let onDelete: () -> Void

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 11) {
                HStack(spacing: 8) {
                    SocialMediaIconView(platform: caption.platform, size: 20)

                    Text(caption.platform.displayName)
                        .font(AppFont.caption(12))
                        .foregroundStyle(AppColor.inkSoft)

                    Text("·").foregroundStyle(AppColor.inkFaint)

                    Text(caption.createdAt.formatted(.relative(presentation: .named)))
                        .font(AppFont.caption(12))
                        .foregroundStyle(AppColor.inkFaint)

                    Spacer(minLength: 0)

                    Button(action: onFavorite) {
                        Image(systemName: caption.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 15))
                            .foregroundStyle(caption.isFavorite ? AppColor.coral : AppColor.inkFaint)
                    }
                }

                Text(caption.text)
                    .font(AppFont.body(15))
                    .foregroundStyle(AppColor.ink)
                    .lineSpacing(3)
                    .lineLimit(6)
                    .textSelection(.enabled)

                HStack(spacing: 10) {
                    Button(action: onCopy) {
                        HStack(spacing: 6) {
                            Image(systemName: justCopied ? "checkmark" : "doc.on.doc")
                                .font(.system(size: 12, weight: .semibold))
                            Text(justCopied ? "Copied" : "Copy")
                                .font(AppFont.label(14))
                        }
                        .foregroundStyle(justCopied ? AppColor.mint : AppColor.coral)
                    }

                    ShareLink(item: caption.text) {
                        HStack(spacing: 6) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 12, weight: .semibold))
                            Text("Share").font(AppFont.label(14))
                        }
                        .foregroundStyle(AppColor.inkSoft)
                    }

                    Spacer()

                    Button(role: .destructive, action: onDelete) {
                        Image(systemName: "trash")
                            .font(.system(size: 13))
                            .foregroundStyle(AppColor.inkFaint)
                    }
                }
            }
        }
    }
}
