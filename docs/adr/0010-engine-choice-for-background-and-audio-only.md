---
status: accepted
date: 2026-12-13
deciders: maintainer
---
# 0010. Choose the iOS playback engine once, at open time, for background play and audio-only

## Context and problem statement

Users want background playback and an audio-only mode that renders no video. TOS (ADR-0006)
cannot keep audio in the background; AVPlayer can, and can play an audio stream alone.
ADR-0007 forbids a handoff during playback, so the app needs a rule for which engine plays.

## Decision

`PlayerEngine.choose` (SmartTubeIOSCore) picks `.tos` or `.avPlayer` once, when
`PlayerRouter.open` runs. AVPlayer plays when `backgroundPlaybackEnabled` or `audioOnlyMode` is
on, or when TOS hit a fatal embed error for the video. TOS plays otherwise, and also when
AVPlayer could not resolve any playable stream (or, in audio-only mode, any audio stream)
before playback started; the router then reopens the video in TOS. The AVPlayer mark wins over
the TOS mark, so a video cannot bounce between engines. `backgroundPlaybackEnabled` defaults to
true (settings version 2 turns it on once for older stores).

This is not the handoff ADR-0007 forbids. The engine never changes while a video plays: the
load-time fallback runs only when no AVPlayer item ever became ready. ADR-0006's "TOS is the
default on iOS" is now conditional: TOS is the default only while both settings are off.

## Consequences

- Good: background audio and audio-only work on iOS with the existing AVPlayer code;
  `PlayerStateStore` detaches the layer in the background and in audio-only mode.
- Good: a video that AVPlayer cannot start opens in TOS, at the cost of the time spent trying.
- Bad: with the default on, most iOS playback moves back to the AVPlayer pipeline and its
  stream-resolution risks (ADR-0006 context). The iOS client now often answers SABR-only, so
  the visionOS client runs first in `exhaustiveRetry` on every platform.

## Alternatives considered

- **Hybrid handoff on background**: rejected by ADR-0007 and not re-proposed.
- **Keep TOS as the only iOS engine**: no background audio and no real audio-only mode.
