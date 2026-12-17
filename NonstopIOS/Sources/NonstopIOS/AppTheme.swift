import SwiftUI

/// Design tokens of the "Night shift" design system. One definition per color, space, radius and text style.
enum AppTheme {
    enum Palette {
        static let background = Color(rgb: 0x0C0920)
        static let surface = Color(rgb: 0x17123A)
        static let raised = Color(rgb: 0x231C52)
        static let text = Color(rgb: 0xF4F2FF)
        static let textSecondary = Color(rgb: 0xBDB9D6)
        static let textMuted = Color(rgb: 0xA19DBE)
        static let border = Color(rgb: 0x2E2666)
        static let accent = Color(rgb: 0xC9B6FF)
        static let accentFill = Color(rgb: 0x6D3BEB)
        static let onAccent = Color(rgb: 0xFFFFFF)
        static let brandGradientTop = Color(rgb: 0x8459F7)
        static let brandGradientBottom = Color(rgb: 0x4B1FC2)
        static let danger = Color(rgb: 0xFF7B7B)
        static let videoBlack = Color(rgb: 0x000000)
        static let scrim = videoBlack.opacity(0.8)
        static let track = videoBlack.opacity(0.7)
    }

    enum Space {
        static let s1: CGFloat = 4
        static let s2: CGFloat = 8
        static let s3: CGFloat = 12
        static let s4: CGFloat = 16
        static let s5: CGFloat = 24
        static let s6: CGFloat = 32
        static let s7: CGFloat = 40
        static let s8: CGFloat = 48
        static let s9: CGFloat = 56
        static let s10: CGFloat = 64
        static let s11: CGFloat = 80
        static let s12: CGFloat = 96
    }

    enum Radius {
        static let xSmall: CGFloat = 4
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 20
        static let extraLarge: CGFloat = 28
    }

    enum Layout {
        static let containerMaxWidth: CGFloat = 672
        static let pageMargin: CGFloat = Space.s4
        static let minimumTouchTarget: CGFloat = 44
        static let hairline: CGFloat = 1
        static let progressBarHeight: CGFloat = 4
        static let thumbnailProgressBarHeight: CGFloat = 3
    }

    enum Typography {
        static let h1 = Font.largeTitle.weight(.semibold)
        static let h2 = Font.title.weight(.semibold)
        static let h3 = Font.title2.weight(.semibold)
        static let h4 = Font.title3.weight(.semibold)
        static let body = Font.callout
        static let bodyStrong = Font.callout.weight(.semibold)
        static let small = Font.footnote
        static let smallStrong = Font.footnote.weight(.semibold)
        static let code = Font.footnote.monospaced()
    }
}

extension Color {
    fileprivate init(rgb: UInt32) {
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255)
    }
}
