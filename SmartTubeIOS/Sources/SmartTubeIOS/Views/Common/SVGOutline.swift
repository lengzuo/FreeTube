import SwiftUI

/// A shape from SVG path data. Supports the absolute commands M, L, H, V, Q and Z only.
struct SVGOutline: Shape {
    let pathData: String
    let viewBox: CGRect

    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width / viewBox.width, rect.height / viewBox.height)
        let fitted = CGAffineTransform(translationX: rect.midX, y: rect.midY)
            .scaledBy(x: scale, y: scale)
            .translatedBy(x: -viewBox.midX, y: -viewBox.midY)
        return outline.applying(fitted)
    }

    private var outline: Path {
        var path = Path()
        let scanner = Scanner(string: pathData)
        func number() -> CGFloat { CGFloat(scanner.scanDouble() ?? 0) }
        func point() -> CGPoint {
            let x = number()
            return CGPoint(x: x, y: number())
        }
        var command: Character = "M"
        while !scanner.isAtEnd {
            if let letter = scanner.scanCharacters(from: .letters)?.last {
                command = letter
                if command == "Z" {
                    path.closeSubpath()
                    continue
                }
            }
            let current = path.currentPoint ?? .zero
            switch command {
            case "M": path.move(to: point())
            case "L": path.addLine(to: point())
            case "H": path.addLine(to: CGPoint(x: number(), y: current.y))
            case "V": path.addLine(to: CGPoint(x: current.x, y: number()))
            case "Q":
                let control = point()
                path.addQuadCurve(to: point(), control: control)
            default: return path
            }
        }
        return path
    }
}
