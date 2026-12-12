import SwiftUI

struct TranscriptSplitLayout<Player: View, Panel: View>: View {
    let isPanelPresented: Bool
    @ViewBuilder let player: (_ isCompact: Bool) -> Player
    @ViewBuilder let panel: Panel

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    private let minimumCompactPlayerHeight: CGFloat = 220
    private let sidePanelWidths: ClosedRange<CGFloat> = 280...380
    private let sidePanelWidthFraction: CGFloat = 0.38

    var body: some View {
        GeometryReader { geo in
            let isStacked = stacksVertically(geo.size)
            let layout = isStacked ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
            let isCompact = isPanelPresented && isStacked
            layout {
                player(isCompact)
                    .frame(height: isCompact ? compactPlayerHeight(geo.size.width) : nil)
                if isPanelPresented {
                    panel
                        .frame(width: isStacked ? nil : sidePanelWidth(geo.size.width))
                }
            }
        }
    }

    private func stacksVertically(_ size: CGSize) -> Bool {
        #if os(iOS)
        horizontalSizeClass == .compact && size.height > size.width
        #else
        false
        #endif
    }

    private func compactPlayerHeight(_ width: CGFloat) -> CGFloat {
        max(width * 9 / 16, minimumCompactPlayerHeight)
    }

    private func sidePanelWidth(_ totalWidth: CGFloat) -> CGFloat {
        min(max(totalWidth * sidePanelWidthFraction, sidePanelWidths.lowerBound), sidePanelWidths.upperBound)
    }
}
