import SwiftUI

/// Tab bar bergaya HUD: border atas 2px, tab aktif berlatar kuning.
struct PixelTabBar<Tab: Hashable>: View {
    struct Item {
        let tab: Tab
        let title: String
        let symbol: String
    }

    let items: [Item]
    @Binding var selection: Tab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.tab) { item in
                let isSelected = item.tab == selection
                Button { selection = item.tab } label: {
                    VStack(spacing: Spacing.xxs) {
                        Image(systemName: item.symbol).font(.system(size: 20, weight: .bold))
                        Text(item.title).pixelText(.labelSm)
                    }
                    .foregroundStyle(PixelPalette.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.xs)
                    .background(isSelected ? PixelPalette.yellow : Color.clear)
                    .overlay(alignment: .top) {
                        if isSelected { Rectangle().fill(PixelPalette.ink).frame(height: 4) }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .background(PixelPalette.panel)
        .overlay(alignment: .top) { Rectangle().fill(PixelPalette.ink).frame(height: 2) }
    }
}
