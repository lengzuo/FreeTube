import Foundation
import Testing

@testable import SmartTubeIOSCore

@Suite("sRGB color contrast")
struct SRGBColorContrastTests {
    private let watchPageTrack = SRGBColor(rgb: 0x1E2220)
    private let outro = SRGBColor(rgb: 0x0202ED)
    private let filler = SRGBColor(rgb: 0x7300AB)

    @Test("White on black has the WCAG maximum ratio of 21")
    func whiteOnBlack() {
        let ratio = SRGBColor.white.contrastRatio(against: SRGBColor(rgb: 0x000000))
        #expect(abs(ratio - 21) < 0.001)
    }

    @Test("Outro and filler colors are below 3:1 on the watch page track")
    func darkCategoriesFailOnTrack() {
        #expect(outro.contrastRatio(against: watchPageTrack) < 2)
        #expect(filler.contrastRatio(against: watchPageTrack) < 2)
    }

    @Test("Lightening brings a dark color to at least the minimum ratio", arguments: [0x0202ED, 0x7300AB, 0x000000])
    func lighteningReachesMinimum(rgb: UInt32) {
        let shown = SRGBColor(rgb: rgb).lightened(toContrast: 3, against: watchPageTrack)
        #expect(shown.contrastRatio(against: watchPageTrack) >= 3)
        #expect(shown.contrastRatio(against: watchPageTrack) < 3.05)
    }

    @Test("Lightening keeps the color's dominant channel")
    func lighteningKeepsHueDirection() {
        let shown = outro.lightened(toContrast: 3, against: watchPageTrack)
        #expect(shown.blue > shown.red)
        #expect(shown.blue > shown.green)
    }

    @Test("A color that already reaches the minimum is unchanged")
    func passingColorUnchanged() {
        let sponsor = SRGBColor(red: 0, green: 0.83, blue: 0)
        #expect(sponsor.lightened(toContrast: 3, against: watchPageTrack) == sponsor)
    }

    @Test("When no tint can reach the minimum, the result is white")
    func unreachableMinimumGivesWhite() {
        #expect(outro.lightened(toContrast: 30, against: watchPageTrack) == .white)
    }
}
