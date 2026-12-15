#if os(iOS)
import SmartTubeIOSCore
import SwiftUI

struct TOSWatchPage: View {
    let video: Video
    let api: InnerTubeAPI
    let onSelect: (Video) -> Void
    let onFallback: () -> Void

    @Environment(TOSPlayerStateStore.self) private var tosState
    @State private var upcomingQueue: [Video] = []

    var body: some View {
        let base = tosState.currentVideo ?? video
        let details = tosState.vm?.videoId == base.id ? tosState.vm?.watchDetails : nil
        let current = details.map(base.merging) ?? base
        WatchPageView(
            video: current,
            content: .make(
                currentVideoId: current.id, upcomingQueue: upcomingQueue,
                related: tosState.vm?.relatedVideos ?? []),
            isLoadingRelated: tosState.vm?.hasLoadedRelatedVideos != true,
            actions: WatchPageActions(
                likeStatus: tosState.vm?.likeStatus ?? .none,
                like: { tosState.vm?.like() },
                dislike: { tosState.vm?.dislike() },
                select: onSelect,
                loadMoreRelated: tosState.vm.flatMap { vm in
                    vm.relatedPager.canLoadMore ? { await vm.loadMoreRelatedVideos() } : nil
                },
                relatedLoadsSettled: tosState.vm?.relatedPager.settledLoads ?? 0,
                openChannel: { WatchPageChannelLink.open(current) { tosState.minimize() } })
        ) {
            TOSPlayerView(video: video, api: api, onFallback: onFallback)
        } progressBar: {
            if let vm = tosState.vm {
                TOSWatchProgressBar(vm: vm)
            } else {
                WatchPageProgressBar(progress: 0, marks: [])
            }
        }
        .environment(\.innerTubeAPI, api)
        .task(id: current.id) {
            upcomingQueue = await CurrentQueueStore.shared.upcomingVideos(after: current)
        }
    }
}

private struct TOSWatchProgressBar: View {
    let vm: TOSPlayerViewModel

    var body: some View {
        WatchPageProgressBar(
            progress: SegmentBarGeometry.progress(currentTime: vm.currentTime, duration: vm.duration),
            marks: SegmentBarGeometry.marks(for: vm.sponsorSegments, duration: vm.duration))
    }
}
#endif
