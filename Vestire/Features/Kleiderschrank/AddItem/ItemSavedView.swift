import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

/// "Ein Liebling mehr." (K-04 · Flow-15): confirmation with an exact undo.
struct ItemSavedView: View {
    let model: AddItemModel
    let onClose: () -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var isUndoing = false

    var body: some View {
        VStack(spacing: VSpacing.l) {
            Spacer()

            image
                .frame(width: 180, height: 180)
                .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: VRadius.card, style: .continuous)
                        .strokeBorder(VColor.border, lineWidth: 1)
                }
                .accessibilityLabel(model.savedItem.map { "Foto von \($0.name)" } ?? "Foto")

            VStack(spacing: VSpacing.s) {
                Text("Ein Liebling mehr.")
                    .vFont(VFont.sheetTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                if let item = model.savedItem {
                    Text("„\(item.name)“ ist jetzt in deinem Kleiderschrank.")
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }

            Spacer()

            VStack(spacing: VSpacing.s) {
                VButton("Noch ein Teil hinzufügen") { model.addAnother() }
                VButton("Zum Kleiderschrank", kind: .secondary) { onClose() }
                VButton("Rückgängig", kind: .tertiary) {
                    isUndoing = true
                    Task {
                        await model.undoSave(in: modelContext)
                        isUndoing = false
                    }
                }
                .disabled(isUndoing)
                .accessibilityHint("Entfernt das Teil und sein Foto wieder")
            }
        }
        .padding(VSpacing.m)
        .onAppear {
            AccessibilityNotification.Announcement("Ein Liebling mehr.").post()
        }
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
    .modelContainer(PreviewData.container(withSamples: false))
}

#Preview("Dark") {
    NavigationStack {
        ItemSavedView(model: .previewSaved()) {}
            .background(VColor.background)
    }
    .modelContainer(PreviewData.container(withSamples: false))
    .preferredColorScheme(.dark)
}
