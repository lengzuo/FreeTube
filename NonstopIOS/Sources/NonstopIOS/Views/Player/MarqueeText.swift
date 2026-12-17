import SwiftUI

struct MarqueeText: View {
    let text: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var textWidth: CGFloat = 0
    @State private var containerWidth: CGFloat = 0
    @State private var cycleStart = Date()

    private enum Motion {
        static let restSeconds: TimeInterval = 4
        static let pointsPerSecond: CGFloat = 30
        static let gap: CGFloat = 56
        static let leadingFade: CGFloat = 10
        static let trailingFade: CGFloat = 22
        static let frameInterval: TimeInterval = 1.0 / 30.0
    }

    private var scrolls: Bool {
        !reduceMotion && textWidth > containerWidth + 0.5
    }

    var body: some View {
        Text(text)
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            .hidden()
            .accessibilityHidden(true)
            .onGeometryChange(for: CGFloat.self, of: \.size.width) { containerWidth = $0 }
            .overlay(alignment: .leading) { content }
            .clipped()
            .mask { if scrolls { edgeFade } else { Rectangle() } }
            .onChange(of: text) { cycleStart = Date() }
    }

    @ViewBuilder
    private var content: some View {
        if scrolls {
            TimelineView(.animation(minimumInterval: Motion.frameInterval)) { timeline in
                HStack(spacing: Motion.gap) {
                    measuredLabel
                    Text(text).lineLimit(1).fixedSize().accessibilityHidden(true)
                }
                .offset(x: offset(at: timeline.date))
            }
        } else {
            measuredLabel
                .frame(maxWidth: containerWidth, alignment: .leading)
        }
    }

    private var measuredLabel: some View {
        Text(text)
            .lineLimit(1)
            .fixedSize(horizontal: scrolls, vertical: false)
            .background {
                Text(text)
                    .lineLimit(1)
                    .fixedSize()
                    .hidden()
                    .accessibilityHidden(true)
                    .onGeometryChange(for: CGFloat.self, of: \.size.width) { textWidth = $0 }
            }
    }

    private var edgeFade: some View {
        HStack(spacing: 0) {
            LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing)
                .frame(width: Motion.leadingFade)
            Rectangle()
            LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing)
                .frame(width: Motion.trailingFade)
        }
    }

    private func offset(at date: Date) -> CGFloat {
        let travel = textWidth + Motion.gap
        let travelSeconds = TimeInterval(travel / Motion.pointsPerSecond)
        let cycle = Motion.restSeconds + travelSeconds
        let phase = date.timeIntervalSince(cycleStart).truncatingRemainder(dividingBy: cycle)
        guard phase > Motion.restSeconds else { return 0 }
        return -CGFloat(phase - Motion.restSeconds) * Motion.pointsPerSecond
    }
}
