import SmartTubeIOSCore
import SwiftUI

// MARK: - ChannelListView
//
// Displays the list of channels the authenticated user subscribes to.
// Shown when the "Channels" chip is selected in the Home chip bar.
// Mirrors the Android ChannelsBrowseFragment channel row layout.

struct ChannelListView: View {
    let channels: [Channel]
    let onSelect: (Channel) -> Void
    #if os(tvOS)
    @FocusState private var focusedChannelId: String?
    #endif

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(channels) { channel in
                    #if os(tvOS)
                    Button {
                        onSelect(channel)
                    } label: {
                        ChannelListRow(channel: channel)
                            .background(
                                focusedChannelId == channel.id
                                    ? Color.primary.opacity(0.12)
                                    : Color.clear
                            )
                    }
                    .buttonStyle(.plain)
                    .focused($focusedChannelId, equals: channel.id)
                    #else
                    ChannelListRow(channel: channel)
                        .contentShape(Rectangle())
                        .onTapGesture { onSelect(channel) }
                    #endif
                    NightShiftDivider()
                        .padding(.leading, ChannelListRow.textLeading)
                }
            }
        }
        .nightShiftPage()
        #if os(tvOS)
        .focusSection()
        #endif
    }
}

// MARK: - ChannelListRow

private struct ChannelListRow: View {
    static let avatarSize: CGFloat = AppTheme.Space.s8
    static let textLeading: CGFloat = AppTheme.Layout.pageMargin + avatarSize + AppTheme.Space.s3

    let channel: Channel

    var body: some View {
        HStack(spacing: AppTheme.Space.s3) {
            avatar
            VStack(alignment: .leading, spacing: AppTheme.Space.s1) {
                Text(channel.title.isEmpty ? "Unknown channel" : channel.title)
                    .font(AppTheme.Typography.bodyStrong)
                    .foregroundStyle(AppTheme.Palette.text)
                    .lineLimit(1)
                if let count = channel.subscriberCount {
                    Text(count)
                        .font(AppTheme.Typography.small)
                        .foregroundStyle(AppTheme.Palette.textSecondary)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(AppTheme.Typography.small)
                .foregroundStyle(AppTheme.Palette.textMuted)
        }
        .padding(.horizontal, AppTheme.Layout.pageMargin)
        .padding(.vertical, AppTheme.Space.s3)
    }

    @ViewBuilder
    private var avatar: some View {
        if let url = channel.thumbnailURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let img):
                    img.resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: Self.avatarSize, height: Self.avatarSize)
                        .clipShape(Circle())
                default:
                    avatarPlaceholder
                }
            }
            .frame(width: Self.avatarSize, height: Self.avatarSize)
        } else {
            avatarPlaceholder
        }
    }

    private var avatarPlaceholder: some View {
        Circle()
            .fill(AppTheme.Palette.raised)
            .frame(width: Self.avatarSize, height: Self.avatarSize)
            .overlay(
                Image(systemName: AppSymbol.personCircle)
                    .font(AppTheme.Typography.h4)
                    .foregroundStyle(AppTheme.Palette.textSecondary)
            )
    }
}
