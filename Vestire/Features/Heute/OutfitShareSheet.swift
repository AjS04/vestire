import SwiftUI
import DesignSystem
import VestireCore

/// "Outfit teilen" (Flow-09a, P-06): shows exactly the picture that will be shared. Nothing leaves the app
/// before the user picks a target in the share sheet of iOS.
struct OutfitShareSheet: View {
    let items: [ClothingItem]

    @Environment(\.dismiss) private var dismiss
    @State private var showsNames = false
    @State private var picture: UIImage?

    private var content: OutfitShareContent {
        OutfitShareContent(itemNames: items.map(\.name), showsNames: showsNames)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                Text("Outfit teilen")
                    .vFont(VFont.cardTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                preview
                Toggle(isOn: $showsNames) {
                    Text("Namen der Teile zeigen")
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textPrimary)
                }
                .tint(VColor.actionPrimary)
                VHintCard("Geteilt wird nur dieses Bild – kein Selfie, kein Farbprofil, kein Standort.")
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.xl)
            .padding(.bottom, VSpacing.m)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) { actions }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(VColor.card)
        .presentationCornerRadius(VRadius.sheet)
        .task(id: showsNames) { picture = await Self.render(items: items, content: content) }
    }

    @ViewBuilder
    private var preview: some View {
        if let picture {
            Image(uiImage: picture)
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: VRadius.card, style: .continuous).strokeBorder(VColor.border, lineWidth: 1)
                }
                .accessibilityLabel("Bild zum Teilen: " + content.allTexts.joined(separator: ", "))
        } else {
            PhotoLoadingView()
                .frame(height: 240)
                .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        }
    }

    private var actions: some View {
        VStack(spacing: VSpacing.s) {
            if let picture {
                let image = Image(uiImage: picture)
                ShareLink(item: image, preview: SharePreview(content.headline, image: image)) { Text("Teilen …") }
                    .buttonStyle(VButtonStyle(kind: .primary))
            } else {
                VButton("Teilen …", isLoading: true) {}
            }
            VButton("Abbrechen", kind: .tertiary) { dismiss() }
        }
        .padding(.horizontal, VSpacing.page)
        .padding(.vertical, VSpacing.s)
        .background(VColor.card)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("VActionBar")
    }

    /// `ImageRenderer` doesn't wait for photos, so they are loaded first.
    static func render(items: [ClothingItem], content: OutfitShareContent) async -> UIImage? {
        var photos: [String: UIImage] = [:]
        for fileName in items.compactMap(\.imageFileName) {
            photos[fileName] = await ThumbnailCache.shared.image(for: fileName, maxPixelSize: 800)
        }
        let card = VShareCard(headline: content.headline, names: content.itemNames, appName: content.appName) {
            FlatLay(items: items, height: 180, cornerRadius: VRadius.input, surface: VColor.card)
                .environment(\.loadedPhotos, photos)
        }
        return card.rendered().map { UIImage(cgImage: $0) }
    }
}

/// "Outfit teilen" in the navigation bar, with its sheet.
struct ShareOutfitButton: View {
    let items: [ClothingItem]
    @State private var isPresented = false

    var body: some View {
        Button("Outfit teilen", systemImage: "square.and.arrow.up") { isPresented = true }
            .tint(VColor.textPrimary)
            .disabled(items.isEmpty)
            .sheet(isPresented: $isPresented) { OutfitShareSheet(items: items) }
    }
}

#Preview("Light") {
    Color.clear.sheet(isPresented: .constant(true)) {
        OutfitShareSheet(items: ClothingItem.makeSamples().prefix(4).map { $0 })
    }
}

#Preview("Dark") {
    Color.clear.sheet(isPresented: .constant(true)) {
        OutfitShareSheet(items: ClothingItem.makeSamples().prefix(4).map { $0 })
    }
    .preferredColorScheme(.dark)
}
