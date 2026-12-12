import Testing

@testable import SmartTubeIOSCore

@Suite("PlayerEngine.choose picks the engine at open time (ADR-0010)")
struct PlayerEngineTests {

    struct Case: CustomTestStringConvertible, Sendable {
        let name: String
        let inputs: PlayerEngine.Inputs
        let expected: PlayerEngine
        var testDescription: String { name }
    }

    static let cases: [Case] = [
        Case(
            name: "TOS on, background off, audio-only off → TOS",
            inputs: .init(useTOSPlayerOnIOS: true, backgroundPlaybackEnabled: false, audioOnlyMode: false),
            expected: .tos),
        Case(
            name: "background on → AVPlayer",
            inputs: .init(useTOSPlayerOnIOS: true, backgroundPlaybackEnabled: true, audioOnlyMode: false),
            expected: .avPlayer),
        Case(
            name: "audio-only on → AVPlayer",
            inputs: .init(useTOSPlayerOnIOS: true, backgroundPlaybackEnabled: false, audioOnlyMode: true),
            expected: .avPlayer),
        Case(
            name: "background and audio-only on → AVPlayer",
            inputs: .init(useTOSPlayerOnIOS: true, backgroundPlaybackEnabled: true, audioOnlyMode: true),
            expected: .avPlayer),
        Case(
            name: "TOS fatal error for this video → AVPlayer",
            inputs: .init(
                useTOSPlayerOnIOS: true, backgroundPlaybackEnabled: false, audioOnlyMode: false,
                isTOSFallbackVideo: true),
            expected: .avPlayer),
        Case(
            name: "AVPlayer found no stream for this video → TOS even with background on",
            inputs: .init(
                useTOSPlayerOnIOS: true, backgroundPlaybackEnabled: true, audioOnlyMode: false,
                isAVPlayerFallbackVideo: true),
            expected: .tos),
        Case(
            name: "AVPlayer found no audio stream in audio-only mode → TOS",
            inputs: .init(
                useTOSPlayerOnIOS: true, backgroundPlaybackEnabled: false, audioOnlyMode: true,
                isAVPlayerFallbackVideo: true),
            expected: .tos),
        Case(
            name: "both engines failed for this video → TOS, so it cannot bounce",
            inputs: .init(
                useTOSPlayerOnIOS: true, backgroundPlaybackEnabled: true, audioOnlyMode: false,
                isTOSFallbackVideo: true, isAVPlayerFallbackVideo: true),
            expected: .tos),
        Case(
            name: "TOS turned off (UI tests) → AVPlayer",
            inputs: .init(useTOSPlayerOnIOS: false, backgroundPlaybackEnabled: false, audioOnlyMode: false),
            expected: .avPlayer),
        Case(
            name: "TOS turned off ignores the AVPlayer fallback mark",
            inputs: .init(
                useTOSPlayerOnIOS: false, backgroundPlaybackEnabled: true, audioOnlyMode: false,
                isAVPlayerFallbackVideo: true),
            expected: .avPlayer),
    ]

    @Test(arguments: cases)
    func choosesEngine(_ testCase: Case) {
        #expect(PlayerEngine.choose(testCase.inputs) == testCase.expected)
    }
}
