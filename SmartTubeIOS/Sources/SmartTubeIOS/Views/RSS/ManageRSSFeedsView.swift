import SmartTubeIOSCore
import SwiftUI

// MARK: - ManageRSSFeedsView

/// Sheet showing the list of saved RSS feeds with toggle-active and swipe-to-delete.

struct ManageRSSFeedsView: View {
    @State private var feeds: [RSSFeedInfo] = []
    @State private var isLoading = true
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView()
                        .tint(AppTheme.Palette.accent)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if feeds.isEmpty {
                    NightShiftEmptyStateView(
                        symbol: "dot.radiowaves.left.and.right",
                        title: "No RSS Feeds",
                        subtitle: "Add a feed from the RSS Feeds screen."
                    )
                } else {
                    List {
                        ForEach(feeds) { feed in
                            feedRow(feed)
                                .nightShiftRow()
                        }
                        .onDelete(perform: deleteFeeds)
                    }
                    .nightShiftList()
                }
            }
            .nightShiftPage()
            .navigationTitle("Manage RSS Feeds")
            #if !os(macOS) && !os(tvOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                await reloadFeeds()
            }
        }
    }

    private func feedRow(_ feed: RSSFeedInfo) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: AppTheme.Space.s1) {
                Text(feed.title)
                    .font(AppTheme.Typography.bodyStrong)
                    .foregroundStyle(AppTheme.Palette.text)
                Text(feed.feedURL.absoluteString)
                    .font(AppTheme.Typography.small)
                    .foregroundStyle(AppTheme.Palette.textSecondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            Spacer()
            Toggle(
                "",
                isOn: Binding(
                    get: { feed.isActive },
                    set: { newValue in
                        Task {
                            await RSSFeedStore.shared.setActive(feed.id, newValue)
                            await reloadFeeds()
                        }
                    }
                )
            )
            .labelsHidden()
        }
        .padding(.vertical, AppTheme.Space.s1)
    }

    private func deleteFeeds(at offsets: IndexSet) {
        let toDelete = offsets.map { feeds[$0] }
        Task {
            for feed in toDelete {
                await RSSFeedStore.shared.removeFeed(id: feed.id)
            }
            await reloadFeeds()
        }
    }

    @MainActor
    private func reloadFeeds() async {
        feeds = await RSSFeedStore.shared.allFeeds()
        isLoading = false
    }
}
