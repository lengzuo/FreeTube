import Foundation
import os

private let captionLog = Logger(subsystem: appSubsystem, category: "Captions")

// MARK: - CaptionsManager

/// Owns caption state: `availableCaptions`, `selectedCaption`, `currentCaptionCue`,
/// `captionCues` (ordered by start time), and `captionFetchTask`. Fully self-contained — no delegate needed.
@MainActor
@Observable
public final class CaptionsManager {

    // MARK: - State

    public var availableCaptions: [CaptionTrack] = []
    public var selectedCaption: CaptionTrack? = nil
    public var currentCaptionCue: CaptionCue? = nil
    public var captionCues: [CaptionCue] = []
    public private(set) var isLoadingCues = false
    private var isSelectedOnlyForTranscript = false

    // Not observed (task handle, not UI state)
    @ObservationIgnored public var captionFetchTask: Task<Void, Never>? = nil

    // MARK: - Init

    public init() {}

    // MARK: - Interface

    public func reset() {
        availableCaptions = []
        selectedCaption = nil
        currentCaptionCue = nil
        captionCues = []
        isSelectedOnlyForTranscript = false
        cancel()
    }

    public func cancel() {
        captionFetchTask?.cancel()
        captionFetchTask = nil
        isLoadingCues = false
    }

    /// Selects a caption track and fetches its VTT cues. Pass `nil` to disable captions.
    /// `currentTime` is captured at call-time to update the cue immediately after fetch.
    public func selectCaption(_ track: CaptionTrack?, currentTime: TimeInterval = 0) {
        selectedCaption = track
        currentCaptionCue = nil
        captionCues = []
        isSelectedOnlyForTranscript = false
        cancel()
        guard let track else { return }
        isLoadingCues = true
        let timeToApply = currentTime
        captionFetchTask = Task { [weak self] in
            guard let self else { return }
            do {
                let parser = WebVTTParser()
                let cues = try await parser.fetchCues(from: track.baseURL)
                guard !Task.isCancelled else { return }
                self.captionCues = cues
                self.isLoadingCues = false
                self.updateCaptionCue(for: timeToApply)
            } catch {
                guard !Task.isCancelled else { return }
                self.isLoadingCues = false
                captionLog.error("Caption fetch failed: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    /// Selects a track for reading, without the user having turned captions on.
    /// Keeps an existing selection and retries it if its cues never arrived.
    public func selectTranscriptCaption(preferredLanguage: String?, currentTime: TimeInterval) {
        if let selectedCaption {
            guard captionCues.isEmpty, !isLoadingCues else { return }
            let wasOnlyForTranscript = isSelectedOnlyForTranscript
            selectCaption(selectedCaption, currentTime: currentTime)
            isSelectedOnlyForTranscript = wasOnlyForTranscript
            return
        }
        guard let track = availableCaptions.match(language: preferredLanguage) ?? availableCaptions.first
        else { return }
        selectCaption(track, currentTime: currentTime)
        isSelectedOnlyForTranscript = true
    }

    public func endTranscriptSelection() {
        guard isSelectedOnlyForTranscript else { return }
        selectCaption(nil)
    }

    /// Updates `currentCaptionCue` for the given playback position.
    public func updateCaptionCue(for time: TimeInterval) {
        guard !captionCues.isEmpty else {
            currentCaptionCue = nil
            return
        }
        currentCaptionCue = captionCues.last(where: { $0.startTime <= time && $0.endTime > time })
    }
}
