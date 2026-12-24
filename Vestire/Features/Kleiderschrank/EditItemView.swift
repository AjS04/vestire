import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// "Teil bearbeiten" (K-08): the details form with the item's current values.
/// The item changes only when the user saves; grid, detail and Heute update by themselves.
struct EditItemView: View {
    @State private var model: AddItemModel
    @Environment(\.dismiss) private var dismiss

    init(item: ClothingItem, wardrobe: any WardrobeRepository) {
        _model = State(initialValue: AddItemModel(editing: item, in: wardrobe))
    }

    var body: some View {
        NavigationStack {
            AddItemDetailsView(model: model) { dismiss() }
        }
        .presentationBackground(VColor.background)
        .presentationCornerRadius(VRadius.sheet)
        // Closing by accident would lose the changes.
        .interactiveDismissDisabled()
    }
}

#Preview("Light") {
    EditItemView(item: ClothingItem.makeSamples()[1], wardrobe: InMemoryWardrobeRepository())
}

#Preview("Dark") {
    EditItemView(item: ClothingItem.makeSamples()[1], wardrobe: InMemoryWardrobeRepository())
        .preferredColorScheme(.dark)
}
