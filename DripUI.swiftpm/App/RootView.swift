import SwiftUI

enum Screen: Equatable {
    case home
    case overview
    case rewards
}

/// Hosts the three screens and moves between them.
///
/// The moves are plain SwiftUI transitions for now (fade for the overview, push for
/// rewards). The shader transitions from the reference recording belong here: iOS 17's
/// `.layerEffect` / `.distortionEffect` can be driven from `screen` on the two layers below.
struct RootView: View {
    @State private var screen: Screen = RootView.launchScreen

    /// Debug builds can start on another screen: `-screen overview` or `-screen rewards`.
    /// For simulator screenshots, where nothing can tap the dock.
    private static var launchScreen: Screen {
        #if DEBUG
        switch UserDefaults.standard.string(forKey: "screen") ?? "" {
        case "overview": return .overview
        case "rewards": return .rewards
        default: return .home
        }
        #else
        return .home
        #endif
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                HomeView(
                    isActive: screen == .home,
                    onOverview: { go(.overview) },
                    onRewards: { go(.rewards) }
                )
                .scaleEffect(screen == .overview ? 1.04 : 1)
                .opacity(screen == .overview ? 0 : 1)
                .offset(x: screen == .rewards ? -geo.size.width * 0.3 : 0)
                .allowsHitTesting(screen == .home)

                if screen == .overview {
                    OverviewView(onClose: { go(.home) })
                        .transition(.opacity.combined(with: .scale(scale: 0.97)))
                        .zIndex(1)
                }

                if screen == .rewards {
                    RewardsView(onBack: { go(.home) })
                        .transition(.move(edge: .trailing))
                        .zIndex(2)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .preferredColorScheme(screen == .rewards ? .dark : .light)
    }

    private func go(_ next: Screen) {
        withAnimation(.smooth(duration: 0.5)) {
            screen = next
        }
    }
}

#Preview {
    RootView()
}
