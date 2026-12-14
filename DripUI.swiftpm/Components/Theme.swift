import SwiftUI

extension Color {
    /// `Color(hex: 0xF8F8F8)`
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

enum Palette {
    static let paper = Color(hex: 0xF8F8F8)
    static let ink = Color(hex: 0x111113)
    static let night = Color(hex: 0x0B0B0D)
    static let card = Color(hex: 0xFAFAFA)
}

/// Slight shrink while pressed, used by the round buttons and the dock.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}

extension View {
    /// Dark text with a light lower edge, for lettering stamped into the metal card.
    func engraved() -> some View {
        self
            .foregroundStyle(Color(hex: 0x222224, opacity: 0.82))
            .shadow(color: Color.white.opacity(0.55), radius: 0, x: 0, y: 1)
    }
}
