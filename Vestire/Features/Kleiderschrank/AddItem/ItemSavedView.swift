import SwiftUI
import DesignSystem
import VestireCore

/// "Ein Liebling mehr." (K-04 · Flow-15): confirmation with an exact undo (toast).
/// In a series of photos it leads to the next one (#153).
struct ItemSavedView: View {
    let model: AddItemModel
    let onClose: () -> Void

    @State private var isUndoing = false
    /// Haptic feedback for "Teil speichern" and "Rückgängig" (#116).
    @State private var haptic: VHapticEvent?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                Image(systemName: "checkmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(VColor.textPrimary)
                    .frame(width: 32, height: 32)
                    .background(VColor.brandSubtle, in: Circle())
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: VSpacing.m) {
                    Text("Ein Liebling mehr.")
                        .vFont(VFont.screenTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    if let item = model.savedItem {
                        Text("„\(item.name)“ ist jetzt dabei.")
                            .vFont(VFont.body)
                            .foregroundStyle(VColor.textSecondary)
                    }
                }

                image
                    .frame(width: 184, height: 184)
                    .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
                    .frame(maxWidth: .infinity)
                    .accessibilityElement()
                    .accessibilityLabel(model.previewImage == nil ? "Noch kein Foto" : "Foto von \(model.savedItem?.name ?? "deinem Teil")")
                    .accessibilityAddTraits(.isImage)

                if let item = model.savedItem {
                    VStack(alignment: .leading, spacing: VSpacing.xs) {
                        Text(item.name)
                            .vFont(VFont.cardTitle)
                            .foregroundStyle(VColor.textPrimary)
                        let meta = Self.meta(for: item)
                        if !meta.isEmpty {
                            Text(meta)
                                .vFont(VFont.footnote)
                                .foregroundStyle(VColor.textSecondary)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }

                VToast("Dein Teil ist im Kleiderschrank", kind: .undo(action: undo))
                    .disabled(isUndoing)
                    .accessibilityHint("Rückgängig entfernt das Teil und sein Foto wieder")
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.m)
            .padding(.bottom, VSpacing.xl)
        }
        .vActionBar {
            if let next = model.series?.nextTitle {
                VButton(LocalizedStringKey(next)) { model.nextPhoto() }
            } else {
                VButton("Noch ein Teil hinzufügen") { model.addAnother() }
            }
            VButton("Zum Kleiderschrank", kind: .tertiary) { onClose() }
        }
        .vHaptic(haptic)
        .onAppear {
            // This screen appears exactly when "Teil speichern" succeeded.
            haptic = VHapticEvent(.saved)
            AccessibilityNotification.Announcement("Ein Liebling mehr.").post()
        }
    }

    private func undo() {
        isUndoing = true
        Task {
            await model.undoSave()
            haptic = VHapticEvent(.undone)
            isUndoing = false
        }
    }

    /// "Uniqlo · M · Herbst / Winter" — empty parts are left out; all four seasons read "Ganzjährig".
    static func meta(for item: ClothingItem) -> String {
        [item.brand, item.size, item.seasons.label]
            .compactMap { $0?.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
    }

    @ViewBuilder
    private var image: some View {
        if let image = model.previewImage {
            VColor.card.overlay {
                if model.savesOriginal {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Image(uiImage: image).resizable().scaledToFit().padding(VSpacing.m)
                }
            }
        } else if let item = model.savedItem {
            GarmentSwatch(colorHex: item.colorHex, symbolName: item.category.symbolName, symbolSize: 48)
        } else {
            VColor.card
        }
    }
}

#Preview("Light") {
    NavigationStack {
        ItemSavedView(model: .previewSaved()) {}
            .background(VColor.background)
    }
}

#Preview("Dark") {
    NavigationStack {
        ItemSavedView(model: .previewSaved()) {}
            .background(VColor.background)
    }
    .preferredColorScheme(.dark)
}

#Preview("Light · mehrere Fotos") {
    NavigationStack {
        ItemSavedView(model: .previewSeries(.saved, position: 1, of: 8)) {}
            .background(VColor.background)
    }
}

#Preview("Dark · mehrere Fotos") {
    NavigationStack {
        ItemSavedView(model: .previewSeries(.saved, position: 1, of: 8)) {}
            .background(VColor.background)
    }
    .preferredColorScheme(.dark)
}
