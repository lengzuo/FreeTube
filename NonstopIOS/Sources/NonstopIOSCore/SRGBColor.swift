import Foundation

public struct SRGBColor: Equatable, Sendable {
    public let red: Double
    public let green: Double
    public let blue: Double

    public init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    public init(rgb: UInt32) {
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255)
    }

    public static let white = SRGBColor(red: 1, green: 1, blue: 1)

    public var relativeLuminance: Double {
        0.2126 * Self.linear(red) + 0.7152 * Self.linear(green) + 0.0722 * Self.linear(blue)
    }

    public func contrastRatio(against other: SRGBColor) -> Double {
        let lighter = max(relativeLuminance, other.relativeLuminance)
        let darker = min(relativeLuminance, other.relativeLuminance)
        return (lighter + 0.05) / (darker + 0.05)
    }

    public func lightened(toContrast minimum: Double, against background: SRGBColor) -> SRGBColor {
        guard contrastRatio(against: background) < minimum else { return self }
        guard Self.white.contrastRatio(against: background) >= minimum else { return Self.white }
        var low = 0.0
        var high = 1.0
        for _ in 0..<24 {
            let middle = (low + high) / 2
            if mixed(towardWhite: middle).contrastRatio(against: background) >= minimum {
                high = middle
            } else {
                low = middle
            }
        }
        return mixed(towardWhite: high)
    }

    private func mixed(towardWhite share: Double) -> SRGBColor {
        SRGBColor(
            red: red + (1 - red) * share, green: green + (1 - green) * share, blue: blue + (1 - blue) * share)
    }

    private static func linear(_ channel: Double) -> Double {
        channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
    }
}
