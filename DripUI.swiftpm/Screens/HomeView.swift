import SwiftUI

/// Screen 1: the "Brands on Drip" feed card with the bottom dock.
struct HomeView: View {
    var isActive: Bool
    var onOverview: () -> Void
    var onRewards: () -> Void

    @State private var brandIndex = 0
    /// 0…1 fill of the bar under the active tab.
    @State private var progress: CGFloat = 0
    /// Bumped on every tab change so the auto-advance timer restarts.
    @State private var cycle = 0

    private let brands = Catalog.brands
    private let tabSeconds: Double = 6

    private var brand: Brand { brands[brandIndex] }

    var body: some View {
        ZStack {
            Palette.paper
                .overlay(alignment: .top) { feedPeek }
                .ignoresSafeArea()

            VStack(spacing: 0) {
                hero
                    .padding(.top, 27)
                dock
                    .padding(.top, 32)
                    .padding(.bottom, 2)
            }
        }
        .task(id: TabClock(cycle: cycle, isActive: isActive)) {
            await runTabTimer()
        }
    }

    // MARK: tab timer

    private struct TabClock: Equatable {
        var cycle: Int
        var isActive: Bool
    }

    @MainActor
    private func runTabTimer() async {
        progress = 0
        guard isActive else { return }
        try? await Task.sleep(for: .milliseconds(60))
        guard !Task.isCancelled else { return }
        withAnimation(.linear(duration: tabSeconds)) {
            progress = 1
        }
        try? await Task.sleep(for: .seconds(tabSeconds))
        guard !Task.isCancelled else { return }
        select((brandIndex + 1) % brands.count)
    }

    private func select(_ index: Int) {
        withAnimation(.snappy(duration: 0.25)) {
            progress = 0
            brandIndex = index
        }
        cycle += 1
    }

    // MARK: pieces

    /// The bottom edge of the previous feed card, peeking in above the status bar.
    private var feedPeek: some View {
        HStack(spacing: 6) {
            Color(hex: 0xE4E4E4)
            Color(hex: 0x0C0C0E)
        }
        .frame(height: 15)
        .padding(.horizontal, 15)
    }

    private var hero: some View {
        VStack(spacing: 0) {
            Text("Brands on Drip")
                .font(.system(size: 30, weight: .medium, design: .serif))
                .foregroundStyle(Color(hex: 0xF6F3EC))
                .padding(.top, 30)

            Text("SHOP THEIR BESTSELLERS")
                .font(.system(size: 12.5, weight: .medium))
                .tracking(2.9)
                .foregroundStyle(Color(hex: 0xF1EFE8))
                .padding(.top, 2)

            brandTabs
                .padding(.top, 19)

            productCarousel
                .padding(.top, 14)

            Button(action: {}) {
                Text("Shop now")
                    .font(.system(size: 16.5))
                    .foregroundStyle(Color(hex: 0x111111))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color(hex: 0xEFEFEF), in: Capsule())
            }
            .buttonStyle(PressableStyle())
            .padding(.horizontal, 15)
            .padding(.top, 24)
        }
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity)
        .background { HeroBackground() }
    }

    private var brandTabs: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: 6) {
                    ForEach(Array(brands.enumerated()), id: \.element.id) { index, item in
                        BrandTab(
                            brand: item,
                            isActive: index == brandIndex,
                            progress: index == brandIndex ? progress : 0,
                            action: { select(index) }
                        )
                        .id(item.id)
                    }
                }
            }
            .contentMargins(.horizontal, 15, for: .scrollContent)
            .scrollIndicators(.hidden)
            .onChange(of: brandIndex) { _, newValue in
                withAnimation(.snappy) {
                    proxy.scrollTo(brands[newValue].id, anchor: .leading)
                }
            }
        }
    }

    private var productCarousel: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 6) {
                    ForEach(brand.products) { product in
                        ProductCard(product: product, brandName: brand.name)
                            .id(product.id)
                    }
                }
                .padding(.horizontal, 15)
            }
            .scrollIndicators(.hidden)
            .onAppear {
                // The reference rests with the first card slightly off the left edge.
                if brand.products.count > 1 {
                    proxy.scrollTo(brand.products[1].id, anchor: UnitPoint(x: 0.71, y: 0.5))
                }
            }
        }
        // A fresh scroll view per brand, so each list starts from its rest position.
        .id(brand.id)
    }

    private var dock: some View {
        HStack(spacing: 10) {
            Button(action: {}) {
                Image(systemName: "house.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Color.black)
                    .frame(width: 58, height: 58)
                    .background(Color.white, in: Circle())
                    .shadow(color: Color.black.opacity(0.14), radius: 11, x: 0, y: 8)
            }
            .accessibilityLabel("Home")

            Button(action: onOverview) {
                VStack(spacing: 1) {
                    Text("HARD TO MISS")
                        .font(.system(size: 10.5, weight: .medium))
                        .fontWidth(.expanded)
                        .tracking(1.2)
                        .foregroundStyle(Color(hex: 0x8F8F92))
                    Text("Brands on Drip")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundStyle(Color.white)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(Color(hex: 0x222224), in: Capsule())
                .overlay {
                    Capsule().strokeBorder(Color.black, lineWidth: 3)
                }
            }

            Button(action: onRewards) {
                Text("01")
                    .font(.system(size: 18, weight: .bold))
                    .fontWidth(.expanded)
                    .foregroundStyle(Color.white)
                    .shadow(color: Color(hex: 0xFFC496, opacity: 0.85), radius: 5)
                    .frame(width: 58, height: 58)
                    .background(Color(hex: 0x050506), in: Circle())
            }
            .accessibilityLabel("Rewards, upgrade 01")
        }
        .buttonStyle(PressableStyle())
        .padding(.horizontal, 15)
    }
}

// MARK: - Brand tab

private struct BrandTab: View {
    let brand: Brand
    let isActive: Bool
    let progress: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: brand.symbol)
                    .font(.system(size: 19, weight: .light))
                    .frame(width: 32, height: 32)
                    .opacity(0.75)
                Text(brand.name.uppercased())
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
            }
            .padding(.leading, 11)
            .padding(.trailing, 17)
            .frame(height: 44)
            .foregroundStyle(isActive ? Color(hex: 0x111111) : Color(hex: 0x3A3A36))
            .background(
                isActive ? Palette.card : Color(hex: 0xF6F4EE, opacity: 0.38),
                in: RoundedRectangle(cornerRadius: 4)
            )
        }
        .buttonStyle(.plain)
        .padding(.bottom, 6)
        // auto-advance progress under the active tab
        .overlay(alignment: .bottomLeading) {
            Rectangle()
                .fill(Color.white)
                .frame(height: 2)
                .scaleEffect(x: progress, y: 1, anchor: .leading)
        }
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}

// MARK: - Product card

private struct ProductCard: View {
    let product: Product
    let brandName: String

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .bottom) {
                Color(hex: product.background)

                ArtView(art: product.art)
                    .frame(width: 152, height: 152)
                    .shadow(color: Color.black.opacity(0.16), radius: 5, x: 0, y: 6)
                    .frame(maxHeight: .infinity)

                Text(product.tag)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color(hex: 0x1C1C1E))
                    .padding(.horizontal, 12)
                    .frame(height: 25)
                    .background(Palette.card, in: Capsule())
                    .padding(.bottom, 12)
            }

            VStack(alignment: .leading, spacing: 0) {
                Text(brandName)
                    .font(.system(size: 12.5))
                    .frame(height: 19)
                Text(product.name)
                    .font(.system(size: 12.5))
                    .foregroundStyle(Color(hex: 0x77777A))
                    .frame(height: 19)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(product.price)
                        .font(.system(size: 13.5, weight: .medium))
                    Text(product.mrp)
                        .font(.system(size: 13.5))
                        .strikethrough()
                        .foregroundStyle(Color(hex: 0x8B8B8E))
                }
                .frame(height: 25)
                Text(product.off)
                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 5)
                    .frame(height: 14)
                    .background(Color(hex: 0x19191B))
                    .padding(.leading, 4)
            }
            .lineLimit(1)
            .foregroundStyle(Color(hex: 0x1C1C1E))
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 19)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card)
        }
        .frame(width: 180)
        .clipShape(RoundedRectangle(cornerRadius: 3))
    }
}

// MARK: - Hero background

/// Grainy green-to-red wash behind the card. Layered gradients plus a noise overlay;
/// a good candidate for a single `.colorEffect` shader later.
private struct HeroBackground: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                LinearGradient(
                    stops: [
                        Gradient.Stop(color: Color(hex: 0x7C9A88), location: 0),
                        Gradient.Stop(color: Color(hex: 0x8C9A82), location: 0.18),
                        Gradient.Stop(color: Color(hex: 0xA29874), location: 0.40),
                        Gradient.Stop(color: Color(hex: 0xAB8552), location: 0.58),
                        Gradient.Stop(color: Color(hex: 0xA8401F), location: 0.78),
                        Gradient.Stop(color: Color(hex: 0xA02F1C), location: 1),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                // teal wash, top left
                blob(Color(hex: 0x468C80, opacity: 0.75), width: w * 1.2, height: h * 0.5)
                    .position(x: 0, y: h * 0.04)
                // grey-olive wash, top right
                blob(Color(hex: 0x8E8C80, opacity: 0.7), width: w * 1.0, height: h * 0.44)
                    .position(x: w, y: h * 0.06)
                // dark smudge under the cards
                blob(Color(hex: 0x2E1812, opacity: 0.8), width: w * 0.6, height: h * 0.07)
                    .position(x: w * 0.3, y: h * 0.865)
                // orange glow along the bottom edge
                blob(Color(hex: 0xE88A30, opacity: 0.9), width: w * 1.0, height: h * 0.14)
                    .position(x: w * 0.22, y: h * 1.01)

                // the darker green brush stroke behind the title
                LinearGradient(
                    stops: [
                        Gradient.Stop(color: Color(hex: 0x28703E, opacity: 0), location: 0),
                        Gradient.Stop(color: Color(hex: 0x28703E, opacity: 0.85), location: 0.4),
                        Gradient.Stop(color: Color(hex: 0x28703E, opacity: 0.7), location: 0.64),
                        Gradient.Stop(color: Color(hex: 0x28703E, opacity: 0), location: 1),
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: w * 0.12, height: h * 0.48)
                .mask {
                    LinearGradient(
                        colors: [Color.black, Color.black, Color.black.opacity(0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .blur(radius: 3)
                .position(x: w * 0.55, y: h * 0.24)

                Image(uiImage: Textures.grain)
                    .resizable(resizingMode: .tile)
                    .blendMode(.overlay)
                    .opacity(0.55)
            }
            .frame(width: w, height: h)
        }
        .clipped()
    }

    private func blob(_ color: Color, width: CGFloat, height: CGFloat) -> some View {
        Ellipse()
            .fill(color)
            .frame(width: width, height: height)
            .blur(radius: min(width, height) * 0.3)
    }
}
