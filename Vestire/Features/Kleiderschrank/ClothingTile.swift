import SwiftUI
import DesignSystem
import VestireCore

/// One grid tile in the Kleiderschrank (Flow-10): image r24, name 16 SB,
/// meta "<Farbe> · <n>× getragen". No card background.
/// Cut-outs sit on `surface/card`; items without a photo show the garment colour with a category symbol.
/// States: Standard, Laden (empty picture, then a spinner), Fehler (the photo file can't be read:
/// "Foto fehlt" on the garment colour), Deaktiviert (`.disabled`: faded picture, secondary text).
struct ClothingTile: View {
    let item: ClothingItem
    var wearCount = 0
    /// Keeps the loading state, for the component gallery. Otherwise the picture decides.
    var staysLoading = false
    @State private var isPhotoMissing = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var meta: String {
        let color = ColorFamily(hex: item.colorHex)?.label ?? item.category.label
        return "\(color) · \(wearCount)× getragen"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Color.clear
                .aspectRatio(169.0 / 168.0, contentMode: .fit)
                .overlay {
                    if staysLoading { PhotoLoadingView() } else { ItemPicture(item: item) { isPhotoMissing = true } }
                }
                .overlay(alignment: .topLeading) {
                    if isPhotoMissing { VPill("Foto fehlt").padding(VSpacing.s) }
                }
                .opacity(isEnabled ? 1 : 0.4)
                .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))

            VStack(alignment: .leading, spacing: VSpacing.s) {
                Text(item.name)
                    .vFont(VFont.bodyEmphasized)
                    .foregroundStyle(isEnabled ? VColor.textPrimary : VColor.textSecondary)
                    .lineLimit(dynamicTypeSize > .large ? nil : 1)
                Text(meta)
                    .vFont(VFont.caption)
                    .foregroundStyle(VColor.textSecondary)
                    .lineLimit(dynamicTypeSize > .large ? nil : 1)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.name), \(item.category.label)")
        .accessibilityValue(isPhotoMissing ? "\(meta), Foto fehlt" : meta)
        // For UI tests: photo or colour surface (not read by VoiceOver).
        .accessibilityIdentifier(item.imageFileName == nil ? "tile.colour" : "tile.photo")
        // A new photo starts again without the mark.
        .onChange(of: item.imageFileName) { isPhotoMissing = false }
    }
}

/// The four states side by side; also part of the component gallery.
struct ClothingTileStates: View {
    var body: some View {
        let samples = ClothingItem.makeSamples()
        let broken = ClothingItem(name: "Blaue Jeans", category: .hose, colorHex: "#2F4F86", imageFileName: "fehlt.png")
        LazyVGrid(columns: [GridItem(spacing: VSpacing.m), GridItem()], alignment: .leading, spacing: VSpacing.m) {
            ClothingTile(item: samples[3], wearCount: 4)
            ClothingTile(item: samples[0], staysLoading: true)
            ClothingTile(item: broken, wearCount: 2)
            ClothingTile(item: samples[9], wearCount: 1).disabled(true)
        }
    }
}

#Preview("Light") { ClothingTileStates().padding(VSpacing.page).background(VColor.background) }
#Preview("Dark") { ClothingTileStates().padding(VSpacing.page).background(VColor.background).preferredColorScheme(.dark) }
