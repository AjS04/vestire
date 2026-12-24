import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// Kleiderschrank → Archiv (Flow-16b, K-09): restore an item or delete it for good (decision R2).
struct ArchiveView: View {
    @State private var model: ArchiveModel

    init(wardrobe: any WardrobeRepository) {
        _model = State(initialValue: ArchiveModel(wardrobe: wardrobe))
    }

    var body: some View {
        ScrollView {
            if model.items.isEmpty {
                VEmptyState(
                    systemImage: "archivebox",
                    title: "Das Archiv ist leer.",
                    message: "Teile, die du archivierst, findest du hier wieder."
                )
                .frame(maxWidth: .infinity)
                .padding(.top, VSpacing.xl)
            } else {
                list
            }
        }
        .frame(maxWidth: .infinity)
        .background(VColor.background)
        .navigationBarTitleDisplayMode(.inline)
        .vOpaqueNavigationBar()
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Archiv")
                    .vFont(VFont.footnote.limited(to: 20))
                    .foregroundStyle(VColor.textSecondary)
            }
        }
        .vDialog(isPresented: Binding(get: { model.itemToDelete != nil }, set: { if !$0 { model.itemToDelete = nil } })) {
            VDialog(
                title: "\(model.itemToDelete?.name ?? "Teil") endgültig löschen?",
                message: "Das Teil und sein Foto werden von deinem iPhone gelöscht. Das lässt sich nicht rückgängig machen.",
                note: "Deine Trageeinträge bleiben erhalten, aber ohne dieses Teil.",
                confirmLabel: "Endgültig löschen",
                onConfirm: {
                    if let item = model.itemToDelete { Task { await model.delete(item) } }
                    model.itemToDelete = nil
                },
                onCancel: { model.itemToDelete = nil }
            )
        }
        .vHaptic(model.haptic)
        .alert("Das hat nicht geklappt", isPresented: Binding(get: { model.error != nil }, set: { if !$0 { model.error = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(model.error ?? "")
        }
    }

    private var list: some View {
        let items = model.items
        let counts = model.wearCounts
        return VStack(alignment: .leading, spacing: VSpacing.m) {
            VStack(alignment: .leading, spacing: VSpacing.s) {
                Text("Archiv")
                    .vFont(VFont.screenTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text(items.count == 1 ? "1 Teil · erscheint nicht in Vorschlägen" : "\(items.count) Teile · erscheinen nicht in Vorschlägen")
                    .vFont(VFont.body)
                    .foregroundStyle(VColor.textSecondary)
            }
            ForEach(items) { item in
                ArchiveRow(
                    item: item,
                    wearCount: counts[item.id] ?? 0,
                    onRestore: { model.restore(item) },
                    onDelete: { model.itemToDelete = item }
                )
            }
            Text("Archivierte Teile bleiben gespeichert, bis du sie wiederherstellst oder löschst.")
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
        }
        .padding(.horizontal, VSpacing.page)
        .padding(.top, VSpacing.s)
        .padding(.bottom, VSpacing.xl)
    }

}

private struct ArchiveRow: View {
    let item: ClothingItem
    let wearCount: Int
    let onRestore: () -> Void
    let onDelete: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var meta: String {
        let date = item.archivedAt.map {
            " am " + $0.formatted(Date.FormatStyle(locale: Locale(identifier: "de_DE")).day().month(.abbreviated))
        } ?? ""
        return "Archiviert\(date) · \(wearCount)× getragen"
    }

    var body: some View {
        VAdaptiveStack(spacing: VSpacing.sm) {
            VAdaptiveStack(spacing: VSpacing.sm) {
                ItemPicture(item: item, symbolSize: 22, cornerRadius: VRadius.input)
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textPrimary)
                    Text(meta)
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
            actions
        }
        .padding(VSpacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))
    }

    /// Next to each other, name and date would have no room, so the menu sits above "Wiederherstellen".
    /// At accessibility sizes both move below the text.
    @ViewBuilder
    private var actions: some View {
        if dynamicTypeSize.isAccessibilitySize {
            HStack(spacing: VSpacing.m) {
                restoreButton
                Spacer(minLength: 0)
                menu
            }
        } else {
            VStack(alignment: .trailing, spacing: 0) {
                menu
                restoreButton
            }
            .fixedSize(horizontal: true, vertical: false)
        }
    }

    private var menu: some View {
        Menu {
            Button("Wiederherstellen", systemImage: "arrow.uturn.backward", action: onRestore)
            Button("Endgültig löschen", systemImage: "trash", role: .destructive, action: onDelete)
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(VColor.textPrimary)
                .frame(width: VSize.minTouchTarget, height: VSize.minTouchTarget, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Mehr zu \(item.name)")
    }

    private var restoreButton: some View {
        // Limited like all button labels, so the long word never breaks.
        VTextButton("Wiederherstellen", style: VFont.footnote.limited(to: 24), action: onRestore)
            .accessibilityLabel("\(item.name) wiederherstellen")
    }
}

private struct ArchivePreview: View {
    let archived: Int

    var body: some View {
        DependenciesPreview { dependencies in
            NavigationStack { ArchiveView(wardrobe: dependencies.wardrobe) }
                .onAppear {
                    for item in dependencies.wardrobe.activeItems.prefix(archived) { try? dependencies.wardrobe.archive(item) }
                }
        }
    }
}

#Preview("Light") { ArchivePreview(archived: 3) }
#Preview("Dark") { ArchivePreview(archived: 3).preferredColorScheme(.dark) }
#Preview("Light · leer") { ArchivePreview(archived: 0) }
#Preview("Dark · große Schrift") {
    ArchivePreview(archived: 2).dynamicTypeSize(.accessibility5).preferredColorScheme(.dark)
}
