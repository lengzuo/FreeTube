import Foundation
import Testing

@testable import SmartTubeIOSCore

@Suite("parseHLSBestAudioPlaylistURL")
struct HLSAudioPlaylistTests {

    private let playlistURL = URL(string: "https://cdn.example.com/hls/master.m3u8")!

    @Test("Picks the audio group of the highest-bandwidth variant")
    func picksAudioOfBestVariant() {
        let manifest = """
            #EXTM3U
            #EXT-X-MEDIA:URI="https://cdn.example.com/a/233.m3u8",TYPE=AUDIO,GROUP-ID="233",NAME="Default",DEFAULT=YES
            #EXT-X-MEDIA:URI="https://cdn.example.com/a/234.m3u8",TYPE=AUDIO,GROUP-ID="234",NAME="Default",DEFAULT=YES
            #EXT-X-MEDIA:URI="https://cdn.example.com/t/en.m3u8",TYPE=SUBTITLES,GROUP-ID="vtt",NAME="English"
            #EXT-X-STREAM-INF:BANDWIDTH=80571,CODECS="avc1.4D4015,mp4a.40.5",RESOLUTION=426x240,AUDIO="233"
            v/240.m3u8
            #EXT-X-STREAM-INF:BANDWIDTH=193192,CODECS="avc1.4D401F,mp4a.40.2",RESOLUTION=854x480,AUDIO="234"
            v/480.m3u8
            """
        #expect(
            parseHLSBestAudioPlaylistURL(from: manifest, baseURL: playlistURL)
                == URL(string: "https://cdn.example.com/a/234.m3u8"))
    }

    @Test("Resolves a relative audio URI against the master URL")
    func resolvesRelativeURI() {
        let manifest = """
            #EXTM3U
            #EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="aac",URI="audio/aac.m3u8"
            #EXT-X-STREAM-INF:BANDWIDTH=1000,AUDIO="aac"
            v.m3u8
            """
        #expect(
            parseHLSBestAudioPlaylistURL(from: manifest, baseURL: playlistURL)
                == URL(string: "https://cdn.example.com/hls/audio/aac.m3u8"))
    }

    @Test("Returns nil when audio is muxed into the variants")
    func muxedAudioReturnsNil() {
        let manifest = """
            #EXTM3U
            #EXT-X-STREAM-INF:BANDWIDTH=1000,CODECS="avc1.4D401F,mp4a.40.2",RESOLUTION=854x480
            v.m3u8
            """
        #expect(parseHLSBestAudioPlaylistURL(from: manifest, baseURL: playlistURL) == nil)
    }
}
