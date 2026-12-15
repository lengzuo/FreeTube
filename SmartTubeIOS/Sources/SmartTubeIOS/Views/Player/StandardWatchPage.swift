#if os(iOS)
import SmartTubeIOSCore
import SwiftUI

struct StandardWatchPage: View {
    let video: Video
    let api: InnerTubeAPI
    let onSelect: (Video) -> Void

    @Environment(PlayerStateStore.self) private var playerState
    @State private var upcomingQueue: [Video] = []

    var body: some View {
        let vm = playerState.vm
        let current = Self.displayed(vm.currentVideo ?? video, loaded: vm.playerInfo?.video)
        WatchPageView(
            video: current,
            content: .make(currentVideoId: current.id, upcomingQueue: upcomingQueue, related: vm.relatedVideos),
            isLoadingRelated: vm.isLoading,
            actions: WatchPageActions(
                likeStatus: vm.likeStatus,
                like: { vm.like() },
                dislike: { vm.dislike() },
                select: onSelect,
                loadMoreRelated: vm.relatedPager.canLoadMore ? { await vm.loadMoreRelatedVideos() } : nil,
                relatedLoadsSettled: vm.relatedPager.settledLoads,
                openChannel: { WatchPageChannelLink.open(current) { playerState.minimize() } })
        ) {
            PlayerView(video: video, api: api)
        } progressBar: {
            StandardWatchProgressBar(vm: vm)
        }
        .environment(\.innerTubeAPI, api)
        .task(id: current.id) {
            upcomingQueue = await CurrentQueueStore.shared.upcomingVideos(after: current)
        }
    }

    private static func displayed(_ video: Video, loaded: Video?) -> Video {
        guard let loaded, loaded.id == video.id else { return video }
        return video.merging(WatchDetails(loaded: loaded))
    }
}

private struct StandardWatchProgressBar: View {
    let vm: PlaybackViewModel

    var body: some View {
        WatchPageProgressBar(
            progress: SegmentBarGeometry.progress(currentTime: vm.currentTime, duration: vm.duration),
            marks: SegmentBarGeometry.marks(for: vm.sponsorSegments, duration: vm.duration))
    }
}
#endif
