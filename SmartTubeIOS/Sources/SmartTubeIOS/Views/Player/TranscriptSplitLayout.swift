import SwiftUI

struct TranscriptSplitLayout<Player: View, Panel: View>: View {
    let isPanelPresented: Bool
    @ViewBuilder let player: Player
    @ViewBuilder let panel: Panel

    private let sidePanelWidths: ClosedRange<CGFloat> = 280...380
    private let sidePanelWidthFraction: CGFloat = 0.38

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 0) {
                player
                if isPanelPresented {
                    panel
                        .frame(width: sidePanelWidth(geo.size.width))
                }
            }
        }
    }

    private func sidePanelWidth(_ totalWidth: CGFloat) -> CGFloat {
        min(max(totalWidth * sidePanelWidthFraction, sidePanelWidths.lowerBound), sidePanelWidths.upperBound)
    }
}
