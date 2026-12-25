import SwiftUI
import DesignSystem
import VestireCore

/// The chosen photo can't be loaded, e.g. because it is only in iCloud and the iPhone is offline (#153).
/// In a series the next photo comes first; otherwise the same one again or another one.
struct PhotoUnreadableView: View {
    let model: AddItemModel
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                Image(systemName: "photo.badge.exclamationmark")
                    .font(.system(size: 28))
                    .foregroundStyle(VColor.actionPrimary)
                    .frame(width: 64, height: 64)
                    .background(VColor.brandSubtle, in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: VSpacing.sm) {
                    Text("Das Foto lässt sich nicht laden.")
                        .vFont(VFont.screenTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text("Vielleicht liegt es nur in iCloud und dein iPhone ist gerade offline. In deiner Mediathek ändert sich nichts.")
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.m)
            .padding(.bottom, VSpacing.xl)
        }
        .vActionBar {
            if let next = model.series?.nextTitle {
                VButton(LocalizedStringKey(next)) { model.nextPhoto() }
                VButton("Erneut versuchen", kind: .secondary) { model.loadPhoto() }
            } else {
                VButton("Erneut versuchen") { model.loadPhoto() }
                if model.isInSeries {
                    VButton("Zum Kleiderschrank", kind: .secondary, action: onClose)
                } else {
                    VButton("Anderes Foto wählen", kind: .secondary) { model.chooseFromLibrary() }
                }
            }
        }
        .onAppear {
            AccessibilityNotification.Announcement("Das Foto lässt sich nicht laden").post()
        }
    }
}

#Preview("Light · mehrere Fotos") {
    NavigationStack {
        PhotoUnreadableView(model: .previewSeries(.unreadable, position: 2, of: 8)) {}
            .background(VColor.background)
    }
}

#Preview("Dark · mehrere Fotos") {
    NavigationStack {
        PhotoUnreadableView(model: .previewSeries(.unreadable, position: 2, of: 8)) {}
            .background(VColor.background)
    }
    .preferredColorScheme(.dark)
}

#Preview("Light · ein Foto") {
    NavigationStack {
        PhotoUnreadableView(model: .preview(.unreadable)) {}
            .background(VColor.background)
    }
}

#Preview("Dark · ein Foto") {
    NavigationStack {
        PhotoUnreadableView(model: .preview(.unreadable)) {}
            .background(VColor.background)
    }
    .preferredColorScheme(.dark)
}
