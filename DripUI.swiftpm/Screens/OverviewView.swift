import SwiftUI

/// Screen 2: every feed card as a row of thumbnails, with the current one marked.
struct OverviewView: View {
    var onClose: () -> Void

    private let rows = Catalog.overview

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(rows) { row in
                        OverviewRowView(row: row)
                            .id(row.id)
                    }
                }
                .padding(.bottom, 110)
            }
            .scrollIndicators(.hidden)
            .onAppear {
                // Rest position from the reference: the row above just peeks in at the top.
                if rows.count > 1 {
                    proxy.scrollTo(rows[1].id, anchor: .top)
                }
            }
        }
        .background {
            Palette.paper.ignoresSafeArea()
        }
        .overlay(alignment: .bottom) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(Color.white)
                    .frame(width: 48, height: 48)
                    .background(Color(hex: 0x0A0A0B), in: Circle())
            }
            .buttonStyle(PressableStyle())
            .accessibilityLabel("Close")
            .padding(.bottom, 7)
        }
    }
}

private struct OverviewRowView: View {
    let row: OverviewRow

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 9) {
                if row.isCurrent {
                    Circle()
                        .fill(Color(hex: 0xC8102E))
                        .frame(width: 8, height: 8)
                }
                Text(row.title)
                    .font(.system(size: 14.5, weight: .medium))
                    .foregroundStyle(Color(hex: 0x1B1B1D))
            }
            .frame(height: 30)

            HStack(spacing: 0) {
                ForEach(row.items) { item in
                    ArtView(art: item.art)
                        .frame(width: item.tile ? 38 : 66, height: 66)
                        .padding(.horizontal, item.tile ? 3 : 0)
                        .background(item.tile ? Color(hex: 0xE6E6E6) : Color.clear)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 11)
        }
        .frame(height: 140, alignment: .top)
    }
}
