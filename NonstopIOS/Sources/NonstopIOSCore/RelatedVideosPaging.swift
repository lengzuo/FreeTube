import Foundation

public struct RelatedVideosPage: Sendable {
    public let videos: [Video]
    public let continuationToken: String?
}

public enum RelatedVideosCursor: Sendable, Equatable {
    case watchNext(token: String)
    case search(query: String, token: String)
}

public struct RelatedVideosBatch: Sendable {
    public let videos: [Video]
    public let next: RelatedVideosCursor?
}

public protocol RelatedVideosFetching: Sendable {
    func fetchRelatedVideos(after cursor: RelatedVideosCursor) async throws -> RelatedVideosBatch
}

extension InnerTubeAPI: RelatedVideosFetching {
    public func fetchRelatedVideos(after cursor: RelatedVideosCursor) async throws -> RelatedVideosBatch {
        switch cursor {
        case .watchNext(let token):
            let body = makeBody(client: webClientContext, continuationToken: token)
            let page = parseRelatedContinuation(from: try await post(endpoint: "next", body: body))
            return RelatedVideosBatch(videos: page.videos, next: page.continuationToken.map { .watchNext(token: $0) })
        case .search(let query, let token):
            let group = try await search(query: query, continuationToken: token)
            return RelatedVideosBatch(
                videos: group.videos, next: group.nextPageToken.map { .search(query: query, token: $0) })
        }
    }
}

extension RelatedVideosCursor {
    public init?(nextInfo: NextInfo) {
        guard let token = nextInfo.relatedContinuationToken else { return nil }
        self = .watchNext(token: token)
    }

    public init?(searchQuery: String, results: VideoGroup) {
        guard let token = results.nextPageToken else { return nil }
        self = .search(query: searchQuery, token: token)
    }
}
