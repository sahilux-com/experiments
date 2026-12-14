import SwiftUI

/// Screen 3: the rewards ladder. Upgrade cards, the locked gifts and the level slider.
struct RewardsView: View {
    var onBack: () -> Void

    /// Selected upgrade (1…10). Optional because it doubles as the card scroll position.
    @State private var level: Int? = 1

    private let upgrades = Catalog.upgrades

    private var current: Upgrade {
        let index = min(max((level ?? 1) - 1, 0), upgrades.count - 1)
        return upgrades[index]
    }

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                topBar
                    .padding(.top, 28)

                cards(width: max(geo.size.width - 70, 200))
                    .padding(.top, 12)

                Text("\(current.spend) away from the \(current.ordinal) free gift\nlike \(Text(current.gift).fontWeight(.semibold).foregroundStyle(Color.white))")
                    .font(.system(size: 14.6))
                    .lineSpacing(5)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color(hex: 0xC4C4C6))
                    .padding(.top, 14)

                Spacer(minLength: 0)
                gifts
                Spacer(minLength: 0)

                LevelSlider(
                    level: Binding(
                        get: { level ?? 1 },
                        set: { newValue in
                            withAnimation(.snappy) { level = newValue }
                        }
                    ),
                    count: upgrades.count
                )
                .animation(.snappy, value: level)
                .padding(.bottom, 16)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .background {
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(hex: 0x505052), location: 0),
                    Gradient.Stop(color: Color(hex: 0x343436), location: 0.12),
                    Gradient.Stop(color: Color(hex: 0x161618), location: 0.30),
                    Gradient.Stop(color: Palette.night, location: 0.40),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
    }

    private var topBar: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.white)
                    .frame(width: 40, height: 40)
                    .background(Color(hex: 0x131316), in: Circle())
            }
            .buttonStyle(PressableStyle())
            .accessibilityLabel("Back")

            Spacer()

            Button(action: {}) {
                Image(systemName: "play.circle")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(Color.white)
            }
            .buttonStyle(PressableStyle())
            .accessibilityLabel("How it works")
            .padding(.trailing, 13)
        }
        .padding(.horizontal, 15)
    }

    private func cards(width: CGFloat) -> some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 16) {
                ForEach(upgrades) { upgrade in
                    UpgradeCard(upgrade: upgrade)
                        .frame(width: width, height: 200)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, 35, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $level)
        .scrollIndicators(.hidden)
        .frame(height: 200)
    }

    private var gifts: some View {
        VStack(spacing: 0) {
            GlassBubble(diameter: 137) {
                ArtView(art: .sockTrio)
                    .frame(width: 107, height: 107)
                DotMatrixLabel(text: "LOCKED", size: 20, pitch: 2)
            }
            .floating(seconds: 3, delay: 0)

            GlassBubble(diameter: 61) {
                ArtView(art: .hamper)
                    .frame(width: 38, height: 38)
                Text("LOCKED")
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.white.opacity(0.7))
            }
            .opacity(0.85)
            .floating(seconds: 3, delay: 1.2)
            .padding(.top, 36)

            Text(current.nextGift)
                .font(.system(size: 5.5, weight: .medium))
                .multilineTextAlignment(.center)
                .foregroundStyle(Color(hex: 0x8E8E91))
                .frame(width: 70)
                .padding(.top, 6)
        }
    }
}

// MARK: - Upgrade card

private struct UpgradeCard: View {
    let upgrade: Upgrade

    var body: some View {
        ZStack {
            // brushed metal: light bands plus fine horizontal streaks
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(hex: 0x9A9A9C), location: 0),
                    Gradient.Stop(color: Color(hex: 0xCFCFD1), location: 0.14),
                    Gradient.Stop(color: Color(hex: 0xA9A9AB), location: 0.30),
                    Gradient.Stop(color: Color(hex: 0xE6E6E8), location: 0.48),
                    Gradient.Stop(color: Color(hex: 0xB3B3B5), location: 0.62),
                    Gradient.Stop(color: Color(hex: 0xDEDEDF), location: 0.80),
                    Gradient.Stop(color: Color(hex: 0x9C9C9E), location: 1),
                ],
                startPoint: UnitPoint(x: 0, y: 0.4),
                endPoint: UnitPoint(x: 1, y: 0.6)
            )
            Image(uiImage: Textures.brushed)
                .resizable()
                .blendMode(.overlay)
                .opacity(0.9)

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    Text("UPGRADE \(upgrade.label)")
                        .font(.system(size: 16))
                        .tracking(2.1)
                    Spacer()
                    Image(systemName: "lock")
                        .font(.system(size: 19, weight: .light))
                }
                .engraved()
                .padding(.horizontal, 2)

                Spacer(minLength: 0)

                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(upgrade.spend)
                        .font(.system(size: 25, weight: .light))
                    Text("lifetime spends")
                        .font(.system(size: 15))
                }
                .engraved()
                .padding(.horizontal, 2)

                meter
                    .padding(.top, 15)
            }
            .padding(.horizontal, 12)
            .padding(.top, 15)
            .padding(.bottom, 11)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.7), Color.black.opacity(0.35)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
        }
        .accessibilityElement(children: .combine)
    }

    private var meter: some View {
        VStack(spacing: 7) {
            HStack {
                Text("₹0 / \(upgrade.spend)")
                    .foregroundStyle(Color(hex: 0xE9E9EA))
                Spacer()
                Text("SHOP FOR \(upgrade.spend) TO UNLOCK")
                    .foregroundStyle(Color(hex: 0x606064))
            }
            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
            .lineLimit(1)

            Capsule()
                .fill(Color(hex: 0x232326))
                .frame(height: 2)
        }
        .padding(.horizontal, 9)
        .frame(height: 46)
        .background(Color(hex: 0x101012), in: RoundedRectangle(cornerRadius: 4))
        .overlay {
            RoundedRectangle(cornerRadius: 4)
                .strokeBorder(Color.white.opacity(0.25), lineWidth: 0.5)
        }
    }
}

// MARK: - Glass bubble

/// A thin-walled glass sphere. Drawn with gradients for now; the refraction and
/// rim iridescence in the reference are shader work for later.
private struct GlassBubble<Content: View>: View {
    let diameter: CGFloat
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        stops: [
                            Gradient.Stop(color: Color.white.opacity(0), location: 0.84),
                            Gradient.Stop(color: Color.white.opacity(0.05), location: 0.92),
                            Gradient.Stop(color: Color.white.opacity(0.2), location: 1),
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: diameter / 2
                    )
                )

            content

            Circle()
                .strokeBorder(Color.white.opacity(0.5), lineWidth: 1)

            // specular arc, top left
            Circle()
                .trim(from: 0.55, to: 0.72)
                .stroke(Color.white.opacity(0.85), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .blur(radius: 0.6)
                .padding(diameter * 0.03)

            // warm rim glint, bottom right
            Circle()
                .trim(from: 0.04, to: 0.2)
                .stroke(Color(hex: 0xFFD6BE, opacity: 0.75), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                .blur(radius: 0.5)
                .padding(diameter * 0.02)
        }
        .frame(width: diameter, height: diameter)
    }
}

private struct Floating: ViewModifier {
    let seconds: Double
    let delay: Double
    @State private var up = false

    func body(content: Content) -> some View {
        content
            .offset(x: up ? 3 : 0, y: up ? -6 : 4)
            .onAppear {
                withAnimation(.easeInOut(duration: seconds).repeatForever(autoreverses: true).delay(delay)) {
                    up = true
                }
            }
    }
}

private extension View {
    /// Slow bob, like the bubbles in the reference.
    func floating(seconds: Double, delay: Double) -> some View {
        modifier(Floating(seconds: seconds, delay: delay))
    }
}

/// Text rendered as a grid of dots, like a small LED sign.
private struct DotMatrixLabel: View {
    let text: String
    let size: CGFloat
    let pitch: CGFloat

    var body: some View {
        let label = Text(text)
            .font(.system(size: size, weight: .bold, design: .monospaced))

        label
            .foregroundStyle(Color.clear)
            .overlay {
                Canvas { context, canvasSize in
                    var dots = Path()
                    let dot = pitch * 0.62
                    let inset = (pitch - dot) / 2
                    var y: CGFloat = 0
                    while y < canvasSize.height {
                        var x: CGFloat = 0
                        while x < canvasSize.width {
                            dots.addEllipse(in: CGRect(x: x + inset, y: y + inset, width: dot, height: dot))
                            x += pitch
                        }
                        y += pitch
                    }
                    context.fill(dots, with: .color(Color.white))
                }
                .mask { label }
            }
            .shadow(color: Color.white.opacity(0.45), radius: 3)
            .accessibilityLabel(text)
    }
}

// MARK: - Level slider

/// The 00–10 ladder. Tap or drag anywhere on it; the knob snaps to the nearest step.
private struct LevelSlider: View {
    @Binding var level: Int
    let count: Int

    private let firstStep: CGFloat = 50
    private let trackY: CGFloat = 66

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let step = (width - firstStep - 35) / CGFloat(max(count, 1))

            ZStack {
                Capsule()
                    .fill(Color(hex: 0x1B1B1E))
                    .frame(width: width - 45, height: 20)
                    .position(x: 30 + (width - 45) / 2, y: trackY)

                ForEach(0...count, id: \.self) { index in
                    Circle()
                        .fill(Color(hex: 0xE4E4E6))
                        .frame(width: 7, height: 7)
                        .position(x: firstStep + CGFloat(index) * step, y: trackY)

                    Text(index < 10 ? "0\(index)" : "\(index)")
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(labelColor(index))
                        .scaleEffect(index == level ? 1.8 : 1)
                        .position(x: firstStep + CGFloat(index) * step, y: index == level ? 30 : 39)
                }

                // marker above the active label
                Circle()
                    .fill(Color.white)
                    .frame(width: 4, height: 4)
                    .position(x: firstStep + CGFloat(level) * step, y: 10)

                orb
                    .position(x: 40, y: trackY)

                knob
                    .position(x: firstStep + CGFloat(level) * step, y: trackY)
            }
            .frame(width: width, height: geo.size.height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let raw = Int(((value.location.x - firstStep) / step).rounded())
                        let next = min(max(raw, 1), count)
                        if next != level {
                            level = next
                        }
                    }
            )
        }
        .frame(height: 90)
        .accessibilityElement()
        .accessibilityLabel("Upgrade level")
        .accessibilityValue("\(level) of \(count)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment:
                level = min(level + 1, count)
            case .decrement:
                level = max(level - 1, 1)
            @unknown default:
                break
            }
        }
    }

    private func labelColor(_ index: Int) -> Color {
        if index == level { return Color.white }
        return index < level ? Color(hex: 0x7B7B7E) : Color(hex: 0x37373A)
    }

    /// The pale green start marker at step 00.
    private var orb: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color(hex: 0xF4FFF8), Color(hex: 0x8FE7C4), Color(hex: 0xCFEAFF)],
                    center: UnitPoint(x: 0.35, y: 0.3),
                    startRadius: 0,
                    endRadius: 14
                )
            )
            .overlay {
                LinearGradient(
                    stops: [
                        Gradient.Stop(color: Color.white.opacity(0), location: 0.38),
                        Gradient.Stop(color: Color.white.opacity(0.95), location: 0.46),
                        Gradient.Stop(color: Color.white.opacity(0), location: 0.58),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .rotationEffect(.degrees(-10))
            }
            .clipShape(Circle())
            .frame(width: 20, height: 20)
    }

    private var knob: some View {
        Circle()
            .fill(
                RadialGradient(
                    stops: [
                        Gradient.Stop(color: Color(hex: 0x77777B), location: 0),
                        Gradient.Stop(color: Color(hex: 0x2C2C2F), location: 0.24),
                        Gradient.Stop(color: Color(hex: 0x121214), location: 0.6),
                        Gradient.Stop(color: Color(hex: 0x0C0C0E), location: 1),
                    ],
                    center: UnitPoint(x: 0.38, y: 0.2),
                    startRadius: 0,
                    endRadius: 30
                )
            )
            .overlay {
                Circle().strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
            }
            .overlay {
                HStack(spacing: 3.5) {
                    ForEach(0..<3, id: \.self) { _ in
                        Capsule()
                            .fill(Color(hex: 0xD9D9DB))
                            .frame(width: 2, height: 11)
                    }
                }
            }
            .frame(width: 40, height: 40)
            .shadow(color: Color.black.opacity(0.7), radius: 4, x: 0, y: 2)
    }
}
