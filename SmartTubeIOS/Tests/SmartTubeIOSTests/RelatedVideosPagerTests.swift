import Testing

@testable import SmartTubeIOS
@testable import SmartTubeIOSCore

private struct FetchFailure: Error {}

private actor FakeRelatedFetcher: RelatedVideosFetching {
    private var script: [Result<RelatedVideosBatch, Error>]
    private var gates: [AsyncStream<Void>]
    private(set) var requestedCursors: [RelatedVideosCursor] = []
    private let startedContinuation: AsyncStream<Void>.Continuation
    nonisolated let started: AsyncStream<Void>

    init(script: [Result<RelatedVideosBatch, Error>], gates: [AsyncStream<Void>] = []) {
        self.script = script
        self.gates = gates
        (started, startedContinuation) = AsyncStream<Void>.makeStream()
    }

    func fetchRelatedVideos(after cursor: RelatedVideosCursor) async throws -> RelatedVideosBatch {
        requestedCursors.append(cursor)
        let result: Result<RelatedVideosBatch, Error> = script.isEmpty ? .failure(FetchFailure()) : script.removeFirst()
        let gate = gates.isEmpty ? nil : gates.removeFirst()
        startedContinuation.yield()
        if let gate {
            for await _ in gate { break }
        }
        try Task.checkCancellation()
        return try result.get()
    }
}

private actor DelayRecorder {
    private(set) var delays: [Duration] = []
    func record(_ delay: Duration) { delays.append(delay) }
}

@MainActor
@Suite("Related videos pager", .timeLimit(.minutes(1)))
struct RelatedVideosPagerTests {

    private func video(_ id: String) -> Video {
        Video(id: id, title: id, channelTitle: "Channel")
    }

    private func batch(_ ids: [String], next: String?) -> Result<RelatedVideosBatch, Error> {
        .success(RelatedVideosBatch(videos: ids.map(video), next: next.map { .watchNext(token: $0) }))
    }

    private func pager(
        _ fetcher: FakeRelatedFetcher, cursor: RelatedVideosCursor? = .watchNext(token: "t0"),
        sleep: @escaping RelatedVideosPager.Sleep = { _ in }
    ) -> RelatedVideosPager {
        let pager = RelatedVideosPager(api: fetcher, sleep: sleep)
        pager.reset(to: cursor)
        return pager
    }

    @Test("canLoadMore follows the cursor")
    func canLoadMoreFollowsCursor() {
        let fetcher = FakeRelatedFetcher(script: [])
        let pager = pager(fetcher, cursor: nil)
        #expect(!pager.canLoadMore)
        pager.reset(to: .watchNext(token: "t"))
        #expect(pager.canLoadMore)
    }

    @Test("With no cursor it returns nothing and fetches nothing")
    func noCursorFetchesNothing() async {
        let fetcher = FakeRelatedFetcher(script: [batch(["a"], next: nil)])
        let pager = pager(fetcher, cursor: nil)
        let videos = await pager.loadMore(excluding: [])
        #expect(videos.isEmpty)
        #expect(await fetcher.requestedCursors.isEmpty)
    }

    @Test("It returns only videos that are not already listed")
    func returnsOnlyNewVideos() async {
        let fetcher = FakeRelatedFetcher(script: [batch(["a", "b", "c"], next: "t1")])
        let pager = pager(fetcher)
        let videos = await pager.loadMore(excluding: ["b"])
        #expect(videos.map(\.id) == ["a", "c"])
    }

    @Test("A video repeated inside one page is returned once")
    func dedupesWithinPage() async {
        let fetcher = FakeRelatedFetcher(script: [batch(["a", "a", "b"], next: nil)])
        let videos = await pager(fetcher).loadMore(excluding: [])
        #expect(videos.map(\.id) == ["a", "b"])
    }

    @Test("It advances the cursor to the next one from the batch")
    func advancesCursor() async {
        let fetcher = FakeRelatedFetcher(script: [batch(["a"], next: "t1"), batch(["b"], next: nil)])
        let pager = pager(fetcher)
        _ = await pager.loadMore(excluding: [])
        #expect(pager.cursor == .watchNext(token: "t1"))
        _ = await pager.loadMore(excluding: ["a"])
        #expect(pager.cursor == nil)
        #expect(!pager.canLoadMore)
        #expect(await fetcher.requestedCursors == [.watchNext(token: "t0"), .watchNext(token: "t1")])
    }

    @Test("It skips a page whose videos are all listed and returns the next page")
    func skipsAllDuplicatePage() async {
        let fetcher = FakeRelatedFetcher(script: [batch(["a"], next: "t1"), batch(["b"], next: "t2")])
        let pager = pager(fetcher)
        let videos = await pager.loadMore(excluding: ["a"])
        #expect(videos.map(\.id) == ["b"])
        #expect(pager.cursor == .watchNext(token: "t2"))
    }

    @Test("Three all-duplicate pages in one load end the list")
    func endsAfterThreeDuplicatePages() async {
        let fetcher = FakeRelatedFetcher(script: [
            batch(["a"], next: "t1"), batch(["a"], next: "t2"), batch(["a"], next: "t3"), batch(["b"], next: nil),
        ])
        let pager = pager(fetcher)
        let videos = await pager.loadMore(excluding: ["a"])
        #expect(videos.isEmpty)
        #expect(!pager.canLoadMore)
        #expect(await fetcher.requestedCursors.count == 3)
    }

    @Test("It stops when an all-duplicate page ends the list")
    func stopsWhenListEnds() async {
        let fetcher = FakeRelatedFetcher(script: [batch(["a"], next: nil), batch(["b"], next: nil)])
        let pager = pager(fetcher)
        let videos = await pager.loadMore(excluding: ["a"])
        #expect(videos.isEmpty)
        #expect(!pager.canLoadMore)
        #expect(await fetcher.requestedCursors.count == 1)
    }

    @Test("A failed fetch is retried with the same cursor")
    func retriesFailedFetch() async {
        let fetcher = FakeRelatedFetcher(script: [.failure(FetchFailure()), batch(["a"], next: "t1")])
        let pager = pager(fetcher)
        let videos = await pager.loadMore(excluding: [])
        #expect(videos.map(\.id) == ["a"])
        #expect(pager.cursor == .watchNext(token: "t1"))
        #expect(await fetcher.requestedCursors == [.watchNext(token: "t0"), .watchNext(token: "t0")])
    }

    @Test("Three failed fetches in a row end the list")
    func endsAfterThreeFailures() async {
        let fetcher = FakeRelatedFetcher(script: [
            .failure(FetchFailure()), .failure(FetchFailure()), .failure(FetchFailure()), batch(["a"], next: nil),
        ])
        let pager = pager(fetcher)
        let videos = await pager.loadMore(excluding: [])
        #expect(videos.isEmpty)
        #expect(!pager.canLoadMore)
        #expect(!pager.isLoading)
        #expect(await fetcher.requestedCursors.count == 3)
    }

    @Test("A cancelled load keeps the cursor so the next load retries it")
    func cancellationKeepsCursor() async {
        let (gate, gateContinuation) = AsyncStream<Void>.makeStream()
        defer { gateContinuation.finish() }
        let fetcher = FakeRelatedFetcher(script: [batch(["a"], next: "t1"), batch(["b"], next: "t2")], gates: [gate])
        let pager = pager(fetcher)
        let load = Task { await pager.loadMore(excluding: []) }
        for await _ in fetcher.started { break }
        load.cancel()
        let cancelled = await load.value
        #expect(cancelled.isEmpty)
        #expect(pager.cursor == .watchNext(token: "t0"))
        #expect(!pager.isLoading)
        #expect(await fetcher.requestedCursors.count == 1)
        let retried = await pager.loadMore(excluding: [])
        #expect(retried.map(\.id) == ["b"])
        #expect(await fetcher.requestedCursors == [.watchNext(token: "t0"), .watchNext(token: "t0")])
    }

    @Test("A call made while a load runs returns nothing and starts no second fetch")
    func noSecondLoadWhileLoading() async {
        let (gate, gateContinuation) = AsyncStream<Void>.makeStream()
        let fetcher = FakeRelatedFetcher(script: [batch(["a"], next: "t1")], gates: [gate])
        let pager = pager(fetcher)
        let firstLoad = Task { await pager.loadMore(excluding: []) }
        for await _ in fetcher.started { break }
        #expect(pager.isLoading)
        let overlapping = await pager.loadMore(excluding: [])
        #expect(overlapping.isEmpty)
        gateContinuation.yield()
        let first = await firstLoad.value
        #expect(first.map(\.id) == ["a"])
        #expect(!pager.isLoading)
        #expect(await fetcher.requestedCursors.count == 1)
    }

    @Test("A reset during a load lets a new load start at once and discards the old load")
    func resetDiscardsInFlightLoad() async {
        let (gate, gateContinuation) = AsyncStream<Void>.makeStream()
        let fetcher = FakeRelatedFetcher(
            script: [batch(["old"], next: "old-next"), batch(["new"], next: "new-next")], gates: [gate])
        let pager = pager(fetcher)
        let oldLoad = Task { await pager.loadMore(excluding: []) }
        for await _ in fetcher.started { break }
        pager.reset(to: .watchNext(token: "n0"))
        #expect(!pager.isLoading)
        let fresh = await pager.loadMore(excluding: [])
        #expect(fresh.map(\.id) == ["new"])
        let settledBeforeStaleEnd = pager.settledLoads
        gateContinuation.yield()
        let stale = await oldLoad.value
        #expect(stale.isEmpty)
        #expect(pager.settledLoads == settledBeforeStaleEnd)
        #expect(pager.cursor == .watchNext(token: "new-next"))
        #expect(!pager.isLoading)
        #expect(await fetcher.requestedCursors == [.watchNext(token: "t0"), .watchNext(token: "n0")])
    }

    @Test("It waits 1 s before the second attempt and 3 s before the third")
    func waitsBetweenRetries() async {
        let recorder = DelayRecorder()
        let fetcher = FakeRelatedFetcher(script: [
            .failure(FetchFailure()), .failure(FetchFailure()), .failure(FetchFailure()),
        ])
        let pager = pager(fetcher, sleep: { await recorder.record($0) })
        _ = await pager.loadMore(excluding: [])
        #expect(await recorder.delays == [.seconds(1), .seconds(3)])
        #expect(await fetcher.requestedCursors.count == 3)
    }

    @Test("Cancelling during a retry wait stops at once and keeps the cursor")
    func cancelDuringRetryWaitKeepsCursor() async {
        let (waitStarted, waitStartedContinuation) = AsyncStream<Void>.makeStream()
        let (gate, gateContinuation) = AsyncStream<Void>.makeStream()
        defer { gateContinuation.finish() }
        let fetcher = FakeRelatedFetcher(script: [.failure(FetchFailure()), batch(["a"], next: "t1")])
        let pager = pager(fetcher) { _ in
            waitStartedContinuation.yield()
            for await _ in gate { break }
            try Task.checkCancellation()
        }
        let load = Task { await pager.loadMore(excluding: []) }
        for await _ in waitStarted { break }
        load.cancel()
        let videos = await load.value
        #expect(videos.isEmpty)
        #expect(pager.cursor == .watchNext(token: "t0"))
        #expect(await fetcher.requestedCursors.count == 1)
    }

    @Test("Reset changes the settled-load counter")
    func resetChangesCounter() {
        let pager = pager(FakeRelatedFetcher(script: []))
        let before = pager.settledLoads
        pager.reset(to: .watchNext(token: "t0"))
        #expect(pager.settledLoads != before)
    }

    @Test("A cancelled load that overlapped a refused call changes the counter, so the kept cursor is fetched again")
    func overlappingCancelChangesCounter() async {
        let (gate, gateContinuation) = AsyncStream<Void>.makeStream()
        defer { gateContinuation.finish() }
        let fetcher = FakeRelatedFetcher(script: [batch(["a"], next: "t1"), batch(["b"], next: "t2")], gates: [gate])
        let pager = pager(fetcher)
        let before = pager.settledLoads
        let firstLoad = Task { await pager.loadMore(excluding: []) }
        for await _ in fetcher.started { break }
        let refused = await pager.loadMore(excluding: [])
        #expect(refused.isEmpty)
        #expect(pager.settledLoads == before)
        firstLoad.cancel()
        _ = await firstLoad.value
        #expect(pager.settledLoads != before)
        let retried = await pager.loadMore(excluding: [])
        #expect(retried.map(\.id) == ["b"])
        #expect(await fetcher.requestedCursors == [.watchNext(token: "t0"), .watchNext(token: "t0")])
    }
}
