import SwiftUI
import UIKit

/// Procedural textures generated once at launch, so the app ships with no image assets.
enum Textures {
    /// Fine grey noise, tiled over the hero gradient for the paper grain.
    static let grain: UIImage = makeImage(width: 128, height: 128, scale: 2) { _, _, rng in
        UInt8.random(in: 40...215, using: &rng)
    }

    /// Horizontal streaks, stretched over the reward cards for the brushed-metal look.
    static let brushed: UIImage = {
        var rowRng = SplitMix64(seed: 7)
        let rows: [Int] = (0..<256).map { _ in Int.random(in: 70...185, using: &rowRng) }
        return makeImage(width: 64, height: 256, scale: 1) { _, y, rng in
            UInt8(clamping: rows[y] + Int.random(in: -14...14, using: &rng))
        }
    }()

    private static func makeImage(
        width: Int,
        height: Int,
        scale: CGFloat,
        value: (Int, Int, inout SplitMix64) -> UInt8
    ) -> UIImage {
        var rng = SplitMix64(seed: 42)
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                let v = value(x, y, &rng)
                let i = (y * width + x) * 4
                bytes[i] = v
                bytes[i + 1] = v
                bytes[i + 2] = v
            }
        }
        guard
            let provider = CGDataProvider(data: Data(bytes) as CFData),
            let image = CGImage(
                width: width,
                height: height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .defaultIntent
            )
        else {
            return UIImage()
        }
        return UIImage(cgImage: image, scale: scale, orientation: .up)
    }
}

/// Small deterministic generator so the textures look the same on every launch.
struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
