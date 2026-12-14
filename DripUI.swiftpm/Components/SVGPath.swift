import SwiftUI

/// Minimal SVG path-data reader: absolute `M`, `L`, `Q`, `C` and `Z` only.
/// Enough to share the silhouettes with the web version of this prototype.
enum SVGPath {
    enum Segment: Equatable {
        case move(CGPoint)
        case line(CGPoint)
        case quad(to: CGPoint, control: CGPoint)
        case curve(to: CGPoint, control1: CGPoint, control2: CGPoint)
        case close
    }

    static func path(_ data: String) -> Path {
        var path = Path()
        for segment in segments(data) {
            switch segment {
            case .move(let p):
                path.move(to: p)
            case .line(let p):
                path.addLine(to: p)
            case .quad(let to, let control):
                path.addQuadCurve(to: to, control: control)
            case .curve(let to, let control1, let control2):
                path.addCurve(to: to, control1: control1, control2: control2)
            case .close:
                path.closeSubpath()
            }
        }
        return path
    }

    static func segments(_ data: String) -> [Segment] {
        var result: [Segment] = []
        var command: Character?
        var numbers: [CGFloat] = []
        var digits = ""

        func endNumber() {
            if let value = Double(digits) {
                numbers.append(CGFloat(value))
            }
            digits = ""
        }

        func endCommand() {
            endNumber()
            guard let command else { return }
            func point(_ i: Int) -> CGPoint {
                CGPoint(x: numbers[i], y: numbers[i + 1])
            }
            switch command {
            case "M":
                var i = 0
                while i + 1 < numbers.count {
                    result.append(i == 0 ? .move(point(i)) : .line(point(i)))
                    i += 2
                }
            case "L":
                var i = 0
                while i + 1 < numbers.count {
                    result.append(.line(point(i)))
                    i += 2
                }
            case "Q":
                var i = 0
                while i + 3 < numbers.count {
                    result.append(.quad(to: point(i + 2), control: point(i)))
                    i += 4
                }
            case "C":
                var i = 0
                while i + 5 < numbers.count {
                    result.append(.curve(to: point(i + 4), control1: point(i), control2: point(i + 2)))
                    i += 6
                }
            case "Z":
                result.append(.close)
            default:
                break
            }
            numbers = []
        }

        for character in data {
            if character.isLetter {
                endCommand()
                command = Character(character.uppercased())
            } else if character == "-" {
                endNumber()
                digits = "-"
            } else if character.isNumber || character == "." {
                digits.append(character)
            } else {
                endNumber()
            }
        }
        endCommand()
        return result
    }
}
