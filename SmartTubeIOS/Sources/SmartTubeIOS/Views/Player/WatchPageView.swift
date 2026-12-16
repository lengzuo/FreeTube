#if os(iOS)
import SmartTubeIOSCore
import SwiftUI

struct WatchPageActions {
    var likeStatus: LikeStatus
    var like: () -> Void
    var dislike: () -> Void
    var select: (Video) -> Void
    var loadMoreRelated: (() async -> Void)?
    var relatedLoadsSettled: Int
    var openChannel: () -> Void
}

enum WatchPageChannelLink {
    @MainActor
    static func open(_ video: Video, minimizePlayer: () -> Void) {
        guard let channelId = video.channelId, !channelId.isEmpty else { return }
        minimizePlayer()
        NotificationCenter.default.post(
            name: .openChannel, object: nil,
            userInfo: ["channelId": channelId, "channelTitle": video.channelTitle])
    }
}

struct WatchPageView<Player: View, ProgressBar: View>: View {
    let video: Video
    let content: WatchPageContent
    let isLoadingRelated: Bool
    let actions: WatchPageActions
    @ViewBuilder let player: Player
    @ViewBuilder let progressBar: ProgressBar

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static var playerAspectRatio: CGFloat { 16.0 / 9.0 }
    // The player must not touch the safe-area edge: its layers use ignoresSafeArea and would grow under the status bar.
    private static var safeAreaDetachGap: CGFloat { 1 }

    var body: some View {
        GeometryReader { geo in
            let isLandscape = geo.size.width > geo.size.height
            let insets = geo.safeAreaInsets
            let stripHeight = isLandscape ? 0 : PortraitControlStripLayout.height(for: dynamicTypeSize)
            let videoHeight = geo.size.width / Self.playerAspectRatio
            VStack(spacing: 0) {
                player
                    .frame(height: isLandscape ? nil : videoHeight + stripHeight)
                    .environment(\.playerControlStripHeight, stripHeight)
                    .environment(
                        \.playerPanelArea,
                        PlayerPanelArea(
                            top: videoHeight,
                            height: geo.size.height + insets.bottom - Self.safeAreaDetachGap - videoHeight,
                            bottomInset: insets.bottom)
                    )
                    .zIndex(1)
                if !isLandscape {
                    progressBar
                }
                WatchPageList(
                    video: video, content: content, isLoadingRelated: isLoadingRelated, actions: actions,
                    bottomInset: insets.bottom
                )
                .frame(maxHeight: isLandscape ? 0 : .infinity)
                .clipped()
                .allowsHitTesting(!isLandscape)
                .accessibilityHidden(isLandscape)
            }
            .padding(.top, isLandscape ? 0 : insets.top + Self.safeAreaDetachGap)
            .background(AppTheme.Palette.background)
            .ignoresSafeArea(edges: isLandscape ? [] : .all)
        }
    }
}

struct WatchPageProgressBar: View {
    let progress: Double
    let marks: [SegmentBarMark]

    var body: some View {
        SegmentProgressBar(
            progress: progress, marks: marks, height: AppTheme.Layout.progressBarHeight,
            trackColor: AppTheme.Palette.raised
        )
        .accessibilityElement()
        .accessibilityLabel(Text("Playback progress", bundle: .module))
        .accessibilityValue(Text(progress, format: .percent.precision(.fractionLength(0))))
        .accessibilityIdentifier(AccessibilityID.WatchPage.progressBar)
    }
}

private struct WatchPageList: View {
    let video: Video
    let content: WatchPageContent
    let isLoadingRelated: Bool
    let actions: WatchPageActions
    let bottomInset: CGFloat

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                WatchPageInfoBlock(video: video, actions: actions)
                NightShiftDivider()
                if !content.queue.isEmpty {
                    sectionHeader(Text("Queue", bundle: .module))
                    rows(content.queue)
                }
                sectionHeader(Text("Related videos", bundle: .module))
                if !content.related.isEmpty {
                    rows(content.related)
                    if let loadMoreRelated = actions.loadMoreRelated {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppTheme.Space.s4)
                            .task(id: [content.related.count, actions.relatedLoadsSettled]) { await loadMoreRelated() }
                            .accessibilityIdentifier(AccessibilityID.WatchPage.loadMoreIndicator)
                    }
                } else if isLoadingRelated {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppTheme.Space.s5)
                } else {
                    Text("No related videos", bundle: .module)
                        .font(AppTheme.Typography.small)
                        .foregroundStyle(AppTheme.Palette.textSecondary)
                        .padding(.horizontal, AppTheme.Layout.pageMargin)
                        .padding(.vertical, AppTheme.Space.s3)
                        .accessibilityIdentifier(AccessibilityID.WatchPage.noRelatedLabel)
                }
            }
            .padding(.bottom, bottomInset)
        }
        .id(video.id)
        .accessibilityIdentifier(AccessibilityID.WatchPage.list)
    }

    private func sectionHeader(_ title: Text) -> some View {
        title
            .font(AppTheme.Typography.bodyStrong)
            .foregroundStyle(AppTheme.Palette.text)
            .padding(.horizontal, AppTheme.Layout.pageMargin)
            .padding(.top, AppTheme.Space.s4)
            .padding(.bottom, AppTheme.Space.s2)
            .accessibilityAddTraits(.isHeader)
    }

    private func rows(_ videos: [Video]) -> some View {
        ForEach(videos) { item in
            Button {
                actions.select(item)
            } label: {
                VideoCardView(video: item, compact: true)
                    .padding(.horizontal, AppTheme.Layout.pageMargin)
                    .padding(.vertical, AppTheme.Space.s2)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(AccessibilityID.WatchPage.row(videoId: item.id))
        }
    }
}

private struct WatchPageInfoBlock: View {
    let video: Video
    let actions: WatchPageActions

    @Environment(AuthService.self) private var authService
    @Environment(\.innerTubeAPI) private var api
    @State private var showDescription = false
    @State private var showPlaylistPicker = false

    private var descriptionText: String { video.description ?? "" }

    private var metaLine: String {
        [video.formattedViewCount, video.publishedTimeText ?? ""]
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Space.s3) {
            if !video.hasPlaceholderTitle {
                titleBlock
            }
            if !video.channelTitle.isEmpty {
                Button(action: actions.openChannel) {
                    Text(video.channelTitle)
                        .font(AppTheme.Typography.bodyStrong)
                        .foregroundStyle(AppTheme.Palette.text)
                        .frame(minHeight: AppTheme.Layout.minimumTouchTarget, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(AccessibilityID.WatchPage.channelButton)
            }
            actionRow
        }
        .padding(.horizontal, AppTheme.Layout.pageMargin)
        .padding(.vertical, AppTheme.Space.s4)
        .sheet(isPresented: $showDescription) {
            WatchPageDescriptionSheet(title: video.title, text: descriptionText)
        }
        .sheet(isPresented: $showPlaylistPicker) {
            PlaylistPickerSheet(mode: .copy, video: video, sourcePlaylistId: nil, api: api) { _ in }
        }
    }

    @ViewBuilder
    private var titleBlock: some View {
        if descriptionText.isEmpty {
            titleLabel
        } else {
            Button {
                showDescription = true
            } label: {
                titleLabel.contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(AccessibilityID.WatchPage.titleButton)
        }
    }

    private var titleLabel: some View {
        VStack(alignment: .leading, spacing: AppTheme.Space.s1) {
            Text(video.title)
                .font(AppTheme.Typography.h4)
                .foregroundStyle(AppTheme.Palette.text)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            if !metaLine.isEmpty {
                Text(metaLine)
                    .font(AppTheme.Typography.small)
                    .foregroundStyle(AppTheme.Palette.textMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var actionRow: some View {
        HStack(spacing: AppTheme.Space.s2) {
            if authService.isSignedIn {
                actionButton(
                    Text("Like", bundle: .module),
                    symbol: actions.likeStatus == .like ? AppSymbol.thumbsUpFill : AppSymbol.thumbsUp,
                    identifier: AccessibilityID.WatchPage.likeButton, action: actions.like)
                actionButton(
                    Text("Dislike", bundle: .module),
                    symbol: actions.likeStatus == .dislike ? AppSymbol.thumbsDownFill : AppSymbol.thumbsDown,
                    identifier: AccessibilityID.WatchPage.dislikeButton, action: actions.dislike)
            }
            if let url = video.shareURL {
                ShareLink(item: url) {
                    actionLabel(Text("Share", bundle: .module), symbol: AppSymbol.share)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(AccessibilityID.WatchPage.shareButton)
            }
            if authService.isSignedIn {
                actionButton(
                    Text("Save", bundle: .module), symbol: AppSymbol.saveToPlaylist,
                    identifier: AccessibilityID.WatchPage.saveButton
                ) { showPlaylistPicker = true }
            }
        }
    }

    private func actionButton(
        _ title: Text, symbol: String, identifier: String, action: @escaping () -> Void
    )
        -> some View
    {
        Button(action: action) { actionLabel(title, symbol: symbol) }
            .buttonStyle(.plain)
            .accessibilityIdentifier(identifier)
    }

    private func actionLabel(_ title: Text, symbol: String) -> some View {
        Label {
            title.lineLimit(1).minimumScaleFactor(0.8)
        } icon: {
            Image(systemName: symbol)
        }
        .font(AppTheme.Typography.smallStrong)
        .foregroundStyle(AppTheme.Palette.text)
        .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTouchTarget)
        .background(AppTheme.Palette.raised, in: Capsule())
        .overlay(Capsule().strokeBorder(AppTheme.Palette.border))
        .contentShape(Capsule())
    }
}

private struct WatchPageDescriptionSheet: View {
    let title: String
    let text: String

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Space.s3) {
                    Text(title).font(AppTheme.Typography.bodyStrong)
                    Text(text).font(AppTheme.Typography.body).textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(AppTheme.Space.s4)
            }
            .navigationTitle(Text("Description", bundle: .module))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Text("Done", bundle: .module)
                    }
                    .accessibilityIdentifier(AccessibilityID.WatchPage.descriptionDoneButton)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
#endif
