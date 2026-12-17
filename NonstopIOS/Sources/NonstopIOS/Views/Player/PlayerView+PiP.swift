#if os(iOS)
import AVKit
import SwiftUI

extension PlayerView {

    func createPiPControllerIfPossible() {
        let pipUITestingOverride = ProcessInfo.processInfo.arguments.contains("--uitesting-enable-pip")
        guard pipController == nil,
            playerLayer.player != nil,
            store.settings.pipEnabled,
            pipUITestingOverride || AVPictureInPictureController.isPictureInPictureSupported()
        else { return }
        let pip = AVPictureInPictureController(playerLayer: playerLayer)
        pip?.canStartPictureInPictureAutomaticallyFromInline = true
        let delegate = PiPDelegate(
            onActiveChange: { active in
                isPiPActive = active
                playerState.isPiPActive = active
            },
            onDidStart: { vm.updateNowPlayingInfo() },
            onWillStart: { playerState.isPiPActive = true },
            onFailedToStart: { playerState.isPiPActive = false }
        )
        pip?.delegate = delegate
        pipDelegate = delegate
        pipController = pip
    }
}
#endif
