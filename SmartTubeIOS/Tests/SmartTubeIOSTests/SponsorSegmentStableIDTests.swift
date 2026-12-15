import Foundation
import Testing

@testable import SmartTubeIOSCore

@Suite("Sponsor segment stable identity")
struct SponsorSegmentStableIDTests {
    @Test("The same API segment fetched twice has the same stable identity")
    func refetchKeepsIdentity() {
        let first = SponsorSegment(start: 10, end: 20, category: .sponsor, apiUUID: "abc")
        let refetched = SponsorSegment(start: 10, end: 20, category: .sponsor, apiUUID: "abc")
        #expect(first.id != refetched.id)
        #expect(first.stableID == refetched.stableID)
    }

    @Test("A segment without an API identifier is identified by its start and category")
    func syntheticSegmentIdentity() {
        let first = SponsorSegment(start: 10, end: 20, category: .outro)
        #expect(first.stableID == SponsorSegment(start: 10, end: 25, category: .outro).stableID)
        #expect(first.stableID != SponsorSegment(start: 10, end: 20, category: .filler).stableID)
        #expect(first.stableID != SponsorSegment(start: 11, end: 20, category: .outro).stableID)
    }
}
