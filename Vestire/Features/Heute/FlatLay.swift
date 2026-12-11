import SwiftUI
import DesignSystem
import VestireCore

/// Outfit "flat-lay" (Flow-07, Flow-09): the item photos arranged freely on
/// `surface/background`, no tiles or labels. Heights follow the garment type (~48–126 pt).
struct FlatLay: View {
    let items: [ClothingItem]
    var height: CGFloat = 150
    var cornerRadius: CGFloat = VRadius.image
    /// `surface/background` inside the outfit card; `surface/card` on a plain page (Flow-09).
    var surface: Color = VColor.background

    var body: some View {
        GeometryReader { proxy in
            let fit = Self.fitScale(for: items.map(\.category), height: height, width: proxy.size.width - 2 * VSpacing.m)
            HStack(alignment: .center, spacing: VSpacing.sm * fit) {
                ForEach(items) { item in
                    piece(item, scale: fit)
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

    /// Shrinks all pieces evenly when they don't fit the width (≤ 1, never enlarges).
    static func fitScale(for categories: [ClothingCategory], height: CGFloat, width: CGFloat) -> CGFloat {
        guard !categories.isEmpty, width > 0 else { return 1 }
        let needed = categories.map { size(for: $0, available: height).width }.reduce(0, +)
            + VSpacing.sm * CGFloat(categories.count - 1)
        return min(1, width / needed)
    }

    private func piece(_ item: ClothingItem, scale: CGFloat) -> some View {
        let base = Self.size(for: item.category, available: height)
        let size = CGSize(width: base.width * scale, height: base.height * scale)
        let isPhoto = item.imageFileName.map { !$0.hasSuffix(".png") } ?? true
        return Group {
            if let fileName = item.imageFileName {
                ItemImage(fileName: fileName, maxPixelSize: 320, cutoutBackground: nil) { swatch(item) }
            } else {
                swatch(item)
            }
        }
        .frame(width: size.width, height: size.height)
        .clipShape(RoundedRectangle(cornerRadius: isPhoto ? VRadius.input : 0, style: .continuous))
    }

    private func swatch(_ item: ClothingItem) -> some View {
        GarmentSwatch(colorHex: item.colorHex, symbolName: item.category.symbolName, symbolSize: 22)
            .clipShape(RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
    }

    /// Long garments are tall, shoes and accessories small (Figma: heights ~48–126 at 150).
    static func size(for category: ClothingCategory, available height: CGFloat) -> CGSize {
        let scale = height / 150
        let base: CGSize = switch category {
        case .jacke, .kleid: CGSize(width: 84, height: 126)
        case .hose: CGSize(width: 62, height: 126)
        case .oberteil: CGSize(width: 84, height: 100)
        case .rock: CGSize(width: 72, height: 90)
        case .schuhe: CGSize(width: 62, height: 48)
        case .accessoire: CGSize(width: 52, height: 52)
        }
        return CGSize(width: base.width * scale, height: base.height * scale)
    }
}

#Preview("Light") {
    FlatLay(items: ClothingItem.makeSamples().prefix(4).map { $0 })
        .padding(VSpacing.page).background(VColor.card)
}

#Preview("Dark") {
    FlatLay(items: ClothingItem.makeSamples().prefix(4).map { $0 }, height: 184, cornerRadius: VRadius.card)
        .padding(VSpacing.page).background(VColor.card)
        .preferredColorScheme(.dark)
}
