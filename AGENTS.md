# FreeTube — agent guide

Native Swift/SwiftUI YouTube client for iOS/iPadOS (17+), macOS Catalyst (14+) and tvOS (17+).
Package `SmartTubeIOS/` (targets `SmartTubeIOSCore` = Foundation-only models/API/stores,
`SmartTubeIOS` = SwiftUI views, view models, services) + Xcode project `SmartTubeApp/`
(iOS+Catalyst app, tvOS app, Share/Safari extensions, Download widget, UI-test targets).
Architecture map: docs/architecture.md · Glossary: CONTEXT.md · Decisions: docs/adr/ · Docs index: docs/README.md
`docs/modernization/**` and `tasks/**` live in the private repo, not in this checkout. Workstream IDs (WS1–WS8) refer to that plan.

## Commands (always via `just`; run `just` to list)
- `just ci` — secrets check + doc links + format check + lint + unit tests. Run before every commit.
- `just build` / `just build-tvos` — simulator builds, no signing needed.
- `just run-sim` — signed simulator build, installed and started. Use it for manual sign-in tests.
- `just test-unit` / `just test-unit-filter <Name>` — Swift Testing package tests (no simulator).
- `just test-ui-legacy` — all UI tests (needs signed-in simulator; 3 workers max, see docs/how-to/run-tests.md).
- `just test-ui-one SmartTubeUITests/<Suite>/<testMethod>` — one UI test. Override the simulator with `just sim="<name>" <recipe>`.
- `just test-smoke` / `just test-ui` need the `Smoke` / `Live` test plans, which do not exist yet (only `FreeTube.xctestplan`).
- Do not run tests with `mcp_xcode_*` tools.
- `just format` — swift-format in place. `just lint` — SwiftLint against the committed baseline.

## Architecture in brief
- App targets depend on the package; `SmartTubeIOS` depends on `SmartTubeIOSCore`; never the reverse.
- `PlayerRouter.open` is the one playback entry. It picks the TOS player (WKWebView IFrame, default on iOS) or the AVPlayer path (`PlaybackViewModel.load` → `exhaustiveRetry` cascade).
- AVPlayer, TOS and Shorts embed players each wire SponsorBlock, watch history and Now Playing separately. A change to one usually needs the same change in the others.
- Share Extension, Siri Shortcuts, Safari Extension and the URL scheme all set `browseViewModel.deepLinkedVideo`. The Safari Extension re-implements `YouTubeLinkHandler.videoID` in JavaScript; keep both in sync.

## Rules that differ from defaults
- Swift 6 strict concurrency everywhere. View models are `@MainActor @Observable`. No `ObservableObject`, `@Published`, Combine, `DispatchQueue`, completion handlers in new code.
- `SmartTubeIOSCore` must stay Foundation-only (no SwiftUI/UIKit/AVFoundation/WebKit). Put platform code in `SmartTubeIOS`.
- One definition per constant/identifier/threshold. Accessibility identifiers come from `AccessibilityID`; SF Symbols from `AppSymbol`; playback timeouts from `PlaybackTuning`.
- Wrap UIKit-only API in `#if os(iOS)`; provide AppKit/tvOS branches. Never nest `NavigationStack`s.
- Never hand-edit `project.pbxproj` (a hook blocks it). New Swift files under synchronized folders are picked up automatically; UI-test files must be added in Xcode.
- Tests: Swift Testing for unit tests; no `Task.sleep`, no live network, fakes at protocol seams. UI tests use `AccessibilityID` and `waitForExistence`, never `sleep`.
- Logging via `os.Logger` (subsystem `AppSubsystem`), never `print`.
- Commits: Conventional Commits with the task ID, e.g. `fix(player): … (#312)`. Install the check: `ln -s ../../scripts/hooks/commit-msg.sh .git/hooks/commit-msg`.

## Gotchas
- Fresh clone: copy `SmartTubeApp/Config/Secrets.xcconfig.example` to `Secrets.xcconfig` before `just build` (CI does the same). Both it and `GoogleService-Info.plist` are gitignored.
- An app from `just build` has no entitlements, so each Keychain write fails with `-34018` and the sign-in is lost at restart. Use `just run-sim`.
- `SmartTubeIOSCore` is not Foundation-only yet: a few files import SwiftUI, AVFoundation, JavaScriptCore, ActivityKit and Network. Do not add more.
- The Simulator cannot decode VP9/AV1 and cannot run PiP; assert stream *selection* in tests, not decoding.
- WKWebView `evaluateJavaScript` has no user activation: PiP/fullscreen cannot be triggered from Swift.
- Authenticated InnerTube calls use the TVHTML5 client on youtubei.googleapis.com with a Bearer token and no API key; the WEB client rejects Bearer tokens. Never call `/oauth2/v3/userinfo` for account info (the TV OAuth client isn't Data-API-v3-enabled) — use `account/accounts` with the TVHTML5 context instead.
- The 16 GB build Mac stalls with > 3 parallel simulator clones; `just` hardcodes 3.
- Playback fallback code (`PlaybackViewModel+Fallback.swift`) is under active decomposition (WS4). Do not add branches there; add a `StreamSource`.
- `swift test` (thus `just test-unit` and `just ci`) fails to build. With Swift 6.2.4, `SmartTubeIOSCore` stops on `SendingRisksDataRace` errors in `InnerTubeAPI+Channel.swift`, `InnerTubeAPI+Player.swift` and `InnerTubeAPI+VideoRenderers.swift` (checked 2026-12-09). Behind that is an older native-macOS break in `TOSPlayerView.swift`/`TOSPlayerViewModel+WebBridge.swift` (`NSImage.pngData()` does not exist). Run the other `just ci` steps one at a time until this is fixed.

## Where things are
- Playback: docs/architecture.md#playback · Tests how-to: docs/how-to/run-tests.md · Device logs: docs/how-to/device-logs.md
- Release: docs/how-to/release.md · Localization: docs/how-to/localization.md

## Claude Code specifics
- This file must stay at 200 lines or less. `.github/workflows/pr.yml` checks it.
- Hooks in `.claude/settings.json` block edits to `project.pbxproj` and format Swift files after each edit.
- `.claude/rules/swift.md` copies the rules of this file for Swift files. Update both together.
- If the skills are installed: use `superpowers:brainstorming` before new features and `superpowers:writing-plans` before multi-step work; plans go to docs/superpowers/plans/.
- If installed: for concurrency questions load the `swift-concurrency` skill; for architecture work load `improve-codebase-architecture`.
- Machine-specific settings go in environment variables, not in this file: `FREETUBE_SIM`, `FREETUBE_TV_SIM`, `FREETUBE_DERIVED_DATA` (see the `justfile`).
