import SwiftUI
import DesignSystem
import VestireCore

/// The photo of an item, or its colour and category symbol while there is none.
struct ItemPicture: View {
    let item: ClothingItem
    var symbolSize: CGFloat = 34
    var cornerRadius: CGFloat = VRadius.card
    /// Called when the item has a photo but its file can't be read.
    var onMissingPhoto: () -> Void = {}

    var body: some View {
        if let fileName = item.imageFileName {
            ItemImage(fileName: fileName) { swatch.onAppear(perform: onMissingPhoto) }
        } else {
            swatch
        }
    }

    private var swatch: some View {
        GarmentSwatch(
            colorHex: item.colorHex, symbolName: item.category.symbolName, symbolSize: symbolSize, cornerRadius: cornerRadius
        )
    }
}

#Preview("Light") {
    ItemPicture(item: ClothingItem.makeSamples()[0]).frame(width: 160, height: 160).padding().background(VColor.background)
}

#Preview("Dark") {
    ItemPicture(item: ClothingItem.makeSamples()[0]).frame(width: 160, height: 160).padding().background(VColor.background)
        .preferredColorScheme(.dark)
}
