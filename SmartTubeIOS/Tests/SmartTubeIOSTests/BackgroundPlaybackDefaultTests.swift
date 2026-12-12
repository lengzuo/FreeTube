import Foundation
import Testing

@testable import SmartTubeIOSCore

@Suite("Background playback is on by default (ADR-0010)")
struct BackgroundPlaybackDefaultTests {

    private func decode(_ json: String) throws -> AppSettings {
        try JSONDecoder().decode(AppSettings.self, from: Data(json.utf8))
    }

    @Test("A fresh install has background playback on")
    func freshDefaultIsOn() {
        #expect(AppSettings().backgroundPlaybackEnabled)
        #expect(AppSettings().settingsVersion == AppSettings.currentSettingsVersion)
    }

    @Test("A version 1 store with the old default false is turned on once")
    func versionOneStoreIsMigratedOn() throws {
        let stored = try decode(#"{"settingsVersion": 1, "backgroundPlaybackEnabled": false, "playbackSpeed": 1.5}"#)
        let migrated = stored.migrated()
        #expect(migrated.backgroundPlaybackEnabled)
        #expect(migrated.settingsVersion == AppSettings.currentSettingsVersion)
        #expect(migrated.playbackSpeed == 1.5)
    }

    @Test("A store without a version is treated as pre-migration")
    func unversionedStoreIsMigratedOn() throws {
        let stored = try decode(#"{"backgroundPlaybackEnabled": false}"#)
        #expect(stored.migrated().backgroundPlaybackEnabled)
    }

    @Test("A version 2 store keeps the user's choice of off")
    func versionTwoStoreKeepsOff() throws {
        let stored = try decode(#"{"settingsVersion": 2, "backgroundPlaybackEnabled": false}"#)
        #expect(stored.migrated().backgroundPlaybackEnabled == false)
    }

    @Test("Migration survives an encode and decode round trip")
    func migrationRoundTrip() throws {
        var settings = AppSettings()
        settings.backgroundPlaybackEnabled = false
        let data = try JSONEncoder().encode(settings)
        let reloaded = try JSONDecoder().decode(AppSettings.self, from: data).migrated()
        #expect(reloaded.backgroundPlaybackEnabled == false)
    }
}
