import SmartTubeIOSCore
import SwiftUI

// MARK: - ChannelSwitcherView
//
// Lists the signed-in account's channels (primary + Brand Accounts) and switches the
// active one. Feed view models reload on `.activeChannelDidChange`.

struct ChannelSwitcherView: View {
    @Environment(AuthService.self) private var auth
    @State private var showSignIn = false
    @State private var isLoading = false

    var body: some View {
        Group {
            if !auth.isSignedIn {
                NightShiftEmptyStateView(
                    symbol: AppSymbol.channel,
                    title: "Not Signed In",
                    subtitle: "Sign in to switch between your channels.",
                    actionTitle: "Sign in with Google"
                ) { showSignIn = true }
            } else if auth.channels.isEmpty {
                if isLoading {
                    ProgressView()
                        .tint(AppTheme.Palette.accent)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    NightShiftEmptyStateView(
                        symbol: AppSymbol.channel,
                        title: "No Channels",
                        subtitle: "Could not load the channels of this account."
                    )
                }
            } else {
                List(auth.channels.filter(\.isPrimary) + auth.channels.filter { !$0.isPrimary }) { channel in
                    channelRow(channel)
                        .nightShiftRow()
                }
                .nightShiftList()
            }
        }
        .nightShiftPage()
        .navigationTitle("Channel")
        .sheet(isPresented: $showSignIn) { SignInView() }
        .task(id: auth.isSignedIn) {
            isLoading = true
            await auth.loadChannelsIfNeeded()
            isLoading = false
        }
    }

    private func channelRow(_ channel: YouTubeChannel) -> some View {
        Button {
            auth.selectChannel(channel)
        } label: {
            HStack(spacing: AppTheme.Space.s3) {
                AsyncImage(url: channel.avatarURL) { phase in
                    if case .success(let image) = phase {
                        image.resizable().scaledToFill()
                    } else {
                        Circle().fill(AppTheme.Palette.raised)
                            .overlay(Image(systemName: "person.fill").foregroundStyle(AppTheme.Palette.textSecondary))
                    }
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())
                VStack(alignment: .leading, spacing: AppTheme.Space.s1) {
                    Text(channel.name)
                        .font(AppTheme.Typography.body)
                        .foregroundStyle(AppTheme.Palette.text)
                    if channel.isPrimary {
                        Text("Primary account", bundle: .module)
                            .font(AppTheme.Typography.small)
                            .foregroundStyle(AppTheme.Palette.textSecondary)
                    }
                }
                Spacer()
                if channel.pageId == auth.activePageId {
                    Image(systemName: AppSymbol.checkmark)
                        .foregroundStyle(AppTheme.Palette.accent)
                }
            }
            .frame(minHeight: AppTheme.Layout.minimumTouchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
