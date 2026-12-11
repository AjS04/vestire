import SwiftUI
import DesignSystem
import VestireCore

/// Outfit "flat-lay" (Flow-07, Flow-09): the item photos as a small collage on `surface/background`,
/// no labels. Jacket left, top above shoes in the middle, trousers/skirt/dress right.
/// Figma at 150 pt: columns 92 / 112 / 72 wide, 126 high, gap 12.
struct FlatLay: View {
    let items: [ClothingItem]
    var height: CGFloat = 150
    var cornerRadius: CGFloat = VRadius.image
    /// `surface/background` inside the outfit card; `surface/card` on a plain page (Flow-09).
    var surface: Color = VColor.background

    private static let gap = VSpacing.sm

    var body: some View {
        GeometryReader { proxy in
            let columns = Self.columns(for: items)
            let available = proxy.size.width - 2 * Self.gap - Self.gap * CGFloat(max(0, columns.count - 1))
            let scale = min(height / 150, available / max(1, columns.map(\.width).reduce(0, +)))
            HStack(spacing: Self.gap) {
                ForEach(columns) { column in
                    stack(column, width: column.width * scale)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .background(surface, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Outfit: " + items.map(\.name).joined(separator: ", "))
    }

    // MARK: - Layout

    struct Column: Identifiable {
        let id: Int
        let width: CGFloat
        let items: [ClothingItem]
    }

    /// Without a jacket the top takes the tall left column.
    static func columns(for items: [ClothingItem]) -> [Column] {
        func pick(_ categories: Set<ClothingCategory>) -> [ClothingItem] { items.filter { categories.contains($0.category) } }
        let jackets = pick([.jacke])
        let left = jackets.isEmpty ? pick([.oberteil]) : jackets
        let middle = jackets.isEmpty ? pick([.schuhe, .accessoire]) : pick([.oberteil]) + pick([.schuhe, .accessoire])
        return [
            Column(id: 0, width: 92, items: left),
            Column(id: 1, width: 112, items: middle),
            Column(id: 2, width: 72, items: pick([.hose, .rock, .kleid])),
        ].filter { !$0.items.isEmpty }
    }

    /// Splits the column height by garment type (Figma: top 66, shoes 48); a single small piece stays small.
    private func stack(_ column: Column, width: CGFloat) -> some View {
        let total = height - 2 * Self.gap
        let weights = column.items.map { Self.weight(of: $0.category) }
        let free = total - Self.gap * CGFloat(column.items.count - 1)
        let unit = free / max(126, weights.reduce(0, +))
        let isPair = column.items.count > 1
        let fill = isPair ? free / weights.reduce(0, +) : unit
        return VStack(spacing: Self.gap) {
            ForEach(Array(zip(column.items, weights)), id: \.0.id) { item, weight in
                piece(item)
                    .frame(width: width, height: weight * fill)
            }
        }
    }

    private static func weight(of category: ClothingCategory) -> CGFloat {
        switch category {
        case .jacke, .kleid, .hose, .rock: 126
        case .oberteil: 84
        case .schuhe, .accessoire: 61
        }
    }

    @ViewBuilder
    private func piece(_ item: ClothingItem) -> some View {
        if let fileName = item.imageFileName {
            let isPhoto = !fileName.hasSuffix(".png")
            ItemImage(fileName: fileName, maxPixelSize: 320, cutoutBackground: nil) { swatch(item) }
                .clipShape(RoundedRectangle(cornerRadius: isPhoto ? VRadius.input : 0, style: .continuous))
        } else {
            swatch(item)
        }
    }

    private func swatch(_ item: ClothingItem) -> some View {
        GarmentSwatch(
            colorHex: item.colorHex,
            symbolName: item.category.symbolName,
            symbolSize: 22,
            cornerRadius: VRadius.input
        )
    }
}

/// Jacket, top, trousers and shoes.
@MainActor private var previewOutfit: [ClothingItem] {
    let samples = ClothingItem.makeSamples()
    return [samples[7], samples[0], samples[3], samples[9]]
}

#Preview("Light") {
    FlatLay(items: previewOutfit)
        .padding(VSpacing.page).background(VColor.card)
}

#Preview("Dark") {
    FlatLay(items: previewOutfit, height: 184, cornerRadius: VRadius.card)
        .padding(VSpacing.page).background(VColor.card)
        .preferredColorScheme(.dark)
}
