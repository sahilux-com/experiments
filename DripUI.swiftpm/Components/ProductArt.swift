import SwiftUI

// Placeholder product art, drawn in code so the dummy UI needs no image assets.
// Swap `ArtView` for real `Image`s later without touching the layouts.

enum ShirtPattern {
    case diamond
    case stripe
}

enum BottleShape {
    case square
    case flask
    case slim
}

/// One placeholder drawing. Colours are `0xRRGGBB`.
enum Art {
    case tee(color: UInt32, sleeves: UInt32? = nil, neck: UInt32? = nil, mark: UInt32? = nil, stripes: UInt32? = nil)
    case polo(color: UInt32)
    case shirt(color: UInt32, long: Bool = false, pattern: ShirtPattern? = nil, pockets: Bool = false)
    case trousers(color: UInt32, wide: Double = 1)
    case cap(color: UInt32, brim: UInt32? = nil, panel: UInt32? = nil, mark: UInt32? = nil)
    case bottle(glass: UInt32, top: UInt32, shape: BottleShape = .square, label: Bool = true)
    case sock(color: UInt32, cuff: UInt32, toe: UInt32? = nil)
    case sockTrio
    case hamper
}

struct ArtView: View {
    let art: Art

    var body: some View {
        Canvas { context, size in
            // Everything below is drawn in a 100 × 100 box.
            context.scaleBy(x: size.width / 100, y: size.height / 100)
            ArtRenderer.draw(art, in: &context)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

private enum Silhouette {
    static let tee = "M36 10 Q50 19 64 10 L90 22 L98 46 L82 52 L78 40 L78 93 Q50 96 22 93 L22 40 L18 52 L2 46 L10 22 Z"
    static let shirtShort = "M38 8 L50 14 L62 8 L88 20 L97 46 L82 52 L78 40 L78 94 L22 94 L22 40 L18 52 L3 46 L12 20 Z"
    static let shirtLong = "M38 8 L50 14 L62 8 L82 16 L97 82 L86 86 L76 42 L77 94 L23 94 L24 42 L14 86 L3 82 L18 16 Z"
    static let sock = "M38 6 L62 6 L62 54 Q62 63 69 67 L85 77 Q95 85 87 93 Q80 98 70 93 L44 79 Q38 75 38 67 Z"
    static let capDome = "M20 60 C15 30 33 17 50 17 C67 17 85 30 80 60 C68 53 32 53 20 60 Z"
    static let capVisor = "M16 60 C34 51 66 51 84 60 C91 70 86 80 77 79 C60 69 40 69 23 79 C14 80 9 70 16 60 Z"
}

private enum ArtRenderer {
    typealias Details = (inout GraphicsContext) -> Void

    static let box = CGRect(x: 0, y: 0, width: 100, height: 100)

    /// Soft top-left light and bottom-right shadow laid over a silhouette.
    static let shade = Gradient(stops: [
        Gradient.Stop(color: Color.white.opacity(0.2), location: 0),
        Gradient.Stop(color: Color.white.opacity(0), location: 0.5),
        Gradient.Stop(color: Color.black.opacity(0.25), location: 1),
    ])

    static func draw(_ art: Art, in ctx: inout GraphicsContext) {
        switch art {
        case let .tee(color, sleeves, neck, mark, stripes):
            shaded(&ctx, Silhouette.tee, fill: Color(hex: color)) { c in
                if let sleeves {
                    let fill = GraphicsContext.Shading.color(Color(hex: sleeves))
                    c.fill(SVGPath.path("M36 10 L10 22 L2 46 L18 52 L22 40 L27 22 Z"), with: fill)
                    c.fill(SVGPath.path("M64 10 L90 22 L98 46 L82 52 L78 40 L73 22 Z"), with: fill)
                }
                if let stripes {
                    let stroke = GraphicsContext.Shading.color(Color(hex: stripes))
                    c.stroke(SVGPath.path("M22 93 Q30 60 40 36"), with: stroke, lineWidth: 3)
                    c.stroke(SVGPath.path("M78 93 Q70 60 60 36"), with: stroke, lineWidth: 3)
                }
                if let mark {
                    let badge = Path(roundedRect: CGRect(x: 43, y: 34, width: 14, height: 10), cornerRadius: 2)
                    c.fill(badge, with: .color(Color(hex: mark)))
                }
            }
            let neckColor = neck.map { Color(hex: $0) } ?? Color.black.opacity(0.22)
            ctx.stroke(SVGPath.path("M36 10 Q50 19 64 10"), with: .color(neckColor), lineWidth: 2.4)

        case let .polo(color):
            shaded(&ctx, Silhouette.tee, fill: Color(hex: color))
            for flap in ["M36 10 L50 20 L45 29 L33 14 Z", "M64 10 L50 20 L55 29 L67 14 Z"] {
                let path = SVGPath.path(flap)
                ctx.fill(path, with: .color(Color(hex: color)))
                ctx.stroke(path, with: .color(Color.white.opacity(0.12)), lineWidth: 0.6)
            }
            ctx.stroke(line(50, 20, 50, 38), with: .color(Color.black.opacity(0.3)), lineWidth: 0.8)

        case let .shirt(color, long, pattern, pockets):
            let outline = long ? Silhouette.shirtLong : Silhouette.shirtShort
            shaded(&ctx, outline, fill: Color(hex: color)) { c in
                switch pattern {
                case .diamond:
                    var diamonds = Path()
                    for x in stride(from: 0.0, to: 100.0, by: 7.0) {
                        for y in stride(from: 0.0, to: 100.0, by: 9.0) {
                            diamonds.move(to: CGPoint(x: x + 3.5, y: y))
                            diamonds.addLine(to: CGPoint(x: x + 7, y: y + 4.5))
                            diamonds.addLine(to: CGPoint(x: x + 3.5, y: y + 9))
                            diamonds.addLine(to: CGPoint(x: x, y: y + 4.5))
                            diamonds.closeSubpath()
                        }
                    }
                    c.fill(diamonds, with: .color(Color(hex: 0x5A3C14, opacity: 0.42)))
                case .stripe:
                    var stripes = Path()
                    for x in stride(from: 0.0, to: 100.0, by: 4.0) {
                        stripes.addRect(CGRect(x: x, y: 0, width: 1.6, height: 100))
                    }
                    c.fill(stripes, with: .color(Color(hex: 0xAA3C5A, opacity: 0.55)))
                case nil:
                    break
                }
                if pockets {
                    let pocket = GraphicsContext.Shading.color(Color.black.opacity(0.09))
                    c.fill(Path(roundedRect: CGRect(x: 29, y: 32, width: 14, height: 14), cornerRadius: 1), with: pocket)
                    c.fill(Path(roundedRect: CGRect(x: 57, y: 32, width: 14, height: 14), cornerRadius: 1), with: pocket)
                }
            }
            for flap in ["M38 8 L50 14 L44 25 L33 13 Z", "M62 8 L50 14 L56 25 L67 13 Z"] {
                ctx.fill(SVGPath.path(flap), with: .color(Color(hex: color)))
            }
            ctx.stroke(line(50, 20, 50, 92), with: .color(Color.black.opacity(0.18)), lineWidth: 0.8)
            for y in stride(from: 28.0, through: 84.0, by: 14.0) {
                ctx.fill(circle(50, y, 1.1), with: .color(Color.black.opacity(0.35)))
            }

        case let .trousers(color, wide):
            let inset = 26 - 4 * wide
            shaded(&ctx, "M31 5 L69 5 L\(100 - inset) 96 L54 96 L50 32 L46 96 L\(inset) 96 Z", fill: Color(hex: color))
            ctx.fill(SVGPath.path("M31 5 L69 5 L69.4 11 L30.6 11 Z"), with: .color(Color.black.opacity(0.14)))
            ctx.stroke(line(50, 11, 50, 30), with: .color(Color.black.opacity(0.22)), lineWidth: 0.8)

        case let .cap(color, brim, panel, mark):
            var c = ctx
            c.translateBy(x: 50, y: 50)
            c.scaleBy(x: 1.28, y: 1.28)
            c.translateBy(x: -50, y: -48)
            let brimColor = Color(hex: brim ?? color)
            shaded(&c, Silhouette.capDome, fill: Color(hex: color)) { inner in
                if let panel {
                    inner.fill(SVGPath.path("M34 58 C32 36 40 20 50 17 C60 20 68 36 66 58 Z"), with: .color(Color(hex: panel)))
                }
                if let mark {
                    let badge = Path(roundedRect: CGRect(x: 43, y: 34, width: 14, height: 12), cornerRadius: 3)
                    inner.fill(badge, with: .color(Color(hex: mark)))
                }
            }
            shaded(&c, Silhouette.capVisor, fill: brimColor)
            c.fill(circle(50, 17, 2.4), with: .color(brimColor))

        case let .bottle(glass, top, shape, label):
            let x: CGFloat = shape == .slim ? 30 : 17
            let width = 100 - x * 2
            let radius: CGFloat = shape == .flask ? 22 : (shape == .slim ? 4 : 6)
            let sheen = Gradient(stops: [
                Gradient.Stop(color: Color.white.opacity(0.55), location: 0),
                Gradient.Stop(color: Color.white.opacity(0.05), location: 0.35),
                Gradient.Stop(color: Color.black.opacity(0.2), location: 1),
            ])
            let stopper = Path(roundedRect: CGRect(x: 38, y: 5, width: 24, height: 22), cornerRadius: 2)
            ctx.fill(stopper, with: .color(Color(hex: top)))
            ctx.fill(stopper, with: .linearGradient(sheen, startPoint: CGPoint(x: 38, y: 0), endPoint: CGPoint(x: 62, y: 0)))
            ctx.fill(Path(CGRect(x: 44, y: 27, width: 12, height: 6)), with: .color(Color.black.opacity(0.25)))
            let body = Path(roundedRect: CGRect(x: x, y: 33, width: width, height: 61), cornerRadius: radius)
            ctx.fill(body, with: .color(Color(hex: glass)))
            ctx.fill(body, with: .linearGradient(sheen, startPoint: CGPoint(x: x, y: 0), endPoint: CGPoint(x: x + width, y: 0)))
            if label {
                ctx.fill(Path(CGRect(x: 40, y: 56, width: 20, height: 2)), with: .color(Color.black.opacity(0.35)))
                ctx.fill(Path(CGRect(x: 43, y: 62, width: 14, height: 1.4)), with: .color(Color.black.opacity(0.25)))
            }

        case let .sock(color, cuff, toe):
            shaded(&ctx, Silhouette.sock, fill: Color(hex: color)) { c in
                c.fill(Path(CGRect(x: 36, y: 6, width: 28, height: 12)), with: .color(Color(hex: cuff)))
                if let toe {
                    c.fill(circle(84, 88, 11), with: .color(Color(hex: toe)))
                }
            }

        case .sockTrio:
            var group = ctx
            rotate(&group, degrees: -34)
            let socks: [(color: UInt32, cuff: UInt32, turn: Double, dx: CGFloat, dy: CGFloat)] = [
                (0x14161C, 0x0C0D11, 22, 22, 0),
                (0xBFC3C8, 0xD5D8DC, 10, 11, 5),
                (0x1D3261, 0x1D3261, -6, -2, 12),
            ]
            for sock in socks {
                var c = group
                c.translateBy(x: sock.dx, y: sock.dy)
                rotate(&c, degrees: sock.turn)
                c.scaleBy(x: 0.78, y: 0.78)
                shaded(&c, Silhouette.sock, fill: Color(hex: sock.color)) { inner in
                    inner.fill(Path(CGRect(x: 36, y: 6, width: 28, height: 12)), with: .color(Color(hex: sock.cuff)))
                }
            }

        case .hamper:
            let glass = SVGPath.path("M26 44 Q50 76 74 44 Z")
            ctx.fill(glass, with: .color(Color.white.opacity(0.16)))
            ctx.stroke(glass, with: .color(Color.white.opacity(0.5)), lineWidth: 1.2)
            ctx.stroke(line(50, 62, 44, 88), with: .color(Color.white.opacity(0.55)), lineWidth: 1.6)
            ctx.fill(Path(ellipseIn: CGRect(x: 30, y: 87, width: 26, height: 6)), with: .color(Color.white.opacity(0.3)))
            let truffles: [(x: CGFloat, y: CGFloat, r: CGFloat, color: UInt32)] = [
                (40, 40, 8, 0x4A2A1C),
                (54, 36, 8, 0x6B3D22),
                (62, 44, 7, 0x3A2016),
                (47, 27, 7, 0x8A9A3A),
                (57, 25, 5, 0xB5651D),
            ]
            for truffle in truffles {
                ctx.fill(circle(truffle.x, truffle.y, truffle.r), with: .color(Color(hex: truffle.color)))
            }
        }
    }

    // MARK: helpers

    private static func shaded(
        _ ctx: inout GraphicsContext,
        _ data: String,
        fill: Color,
        details: Details? = nil
    ) {
        let path = SVGPath.path(data)
        ctx.fill(path, with: .color(fill))
        var inner = ctx
        inner.clip(to: path)
        details?(&inner)
        inner.fill(
            Path(box),
            with: .linearGradient(shade, startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 100, y: 100))
        )
    }

    private static func rotate(_ ctx: inout GraphicsContext, degrees: Double) {
        ctx.translateBy(x: 50, y: 50)
        ctx.rotate(by: .degrees(degrees))
        ctx.translateBy(x: -50, y: -50)
    }

    private static func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
    }

    private static func line(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: x1, y: y1))
        path.addLine(to: CGPoint(x: x2, y: y2))
        return path
    }
}
