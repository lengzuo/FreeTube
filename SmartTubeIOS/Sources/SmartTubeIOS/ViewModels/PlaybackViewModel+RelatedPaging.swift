import SmartTubeIOSCore

extension PlaybackViewModel {
    func loadMoreRelatedVideos() async {
        guard let videoId = currentVideo?.id else { return }
        let listedIds = Set(relatedVideos.map(\.id)).union([videoId])
        let fresh = await relatedPager.loadMore(excluding: listedIds)
        guard currentVideo?.id == videoId else { return }
        relatedVideos += fresh
    }
}
