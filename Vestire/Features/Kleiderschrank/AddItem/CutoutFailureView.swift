import SwiftUI
import DesignSystem
import VestireCore

/// Step 4 · Failure (K-02 · Flow-13a): original photo, three tips, retry or save without cut-out.
struct CutoutFailureView: View {
    let model: AddItemModel

    private let tips: [(symbol: String, text: String)] = [
        ("sun.max", "Bei Tageslicht fotografieren"),
        ("photo", "Ruhiger, einfarbiger Hintergrund"),
        ("sparkles", "Teil flach und ganz zeigen"),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                VStack(alignment: .leading, spacing: VSpacing.sm) {
                    Text("Das hat nicht geklappt.")
                        .vFont(VFont.screenTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text("Der Hintergrund ließ sich nicht sauber vom Teil trennen.")
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textSecondary)
                }

                if let original = model.original {
                    VColor.card
                        .overlay { Image(uiImage: original).resizable().scaledToFill() }
                        .frame(height: 220)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
                        .accessibilityElement()
                        .accessibilityLabel("Dein Originalfoto")
                }

                Text("So klappt es meistens")
                    .vFont(VFont.cardTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                VListGroup(cornerRadius: VRadius.image) {
                    ForEach(tips, id: \.symbol) { tip in
                        HStack(spacing: VSpacing.sm) {
                            Image(systemName: tip.symbol)
                                .font(.system(size: 18))
                                .foregroundStyle(VColor.textPrimary)
                                .frame(width: 20)
                                .accessibilityHidden(true)
                            Text(tip.text)
                                .vFont(VFont.body)
                                .foregroundStyle(VColor.textPrimary)
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, VSpacing.sm)
                        .padding(.horizontal, VSpacing.m)
                        .frame(minHeight: VSize.rowHeight)
                    }
                }
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.m)
            .padding(.bottom, VSpacing.xl)
        }
        .vActionBar {
            VButton("Erneut fotografieren") { model.retake() }
            VButton(model.isPhotoOnly ? "Ohne Freistellen verwenden" : "Ohne Freistellen speichern", kind: .secondary) {
                model.continueWithoutCutout()
            }
            .accessibilityHint("Das Originalfoto verwenden und Angaben prüfen")
            SkipPhotoButton(model: model)
        }
        .onAppear {
            AccessibilityNotification.Announcement("Freistellen hat nicht geklappt").post()
        }
    }
}

#Preview("Light") {
    NavigationStack {
        CutoutFailureView(model: .preview(.failure(.noInstance)))
            .background(VColor.background)
    }
}

#Preview("Dark") {
    NavigationStack {
        CutoutFailureView(model: .preview(.failure(.noInstance)))
            .background(VColor.background)
    }
    .preferredColorScheme(.dark)
}

#Preview("Light · mehrere Fotos") {
    NavigationStack {
        CutoutFailureView(model: .previewSeries(.failure(.noInstance), position: 2, of: 8))
            .background(VColor.background)
    }
}

#Preview("Dark · mehrere Fotos") {
    NavigationStack {
        CutoutFailureView(model: .previewSeries(.failure(.noInstance), position: 2, of: 8))
            .background(VColor.background)
    }
    .preferredColorScheme(.dark)
}
