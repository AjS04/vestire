import SwiftUI
import DesignSystem
import VestireCore

/// Step 4 · Failure (K-02 · Flow-13a): original photo, three tips, retry or save without cut-out.
struct CutoutFailureView: View {
    let model: AddItemModel

    private struct Tip: Identifiable {
        let id: String
        let symbol: String
        let text: LocalizedStringKey
    }

    private let tips = [
        Tip(id: "Licht", symbol: "sun.max", text: "Fotografiere bei gleichmäßigem Tageslicht, ohne harte Schatten."),
        Tip(id: "Hintergrund", symbol: "square.dashed", text: "Leg das Teil auf eine ruhige, einfarbige Fläche, die sich farblich abhebt."),
        Tip(id: "Lage", symbol: "viewfinder", text: "Breite das Teil glatt aus und fotografiere es ganz, möglichst von oben.")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: VSpacing.l) {
                if let original = model.original {
                    Image(uiImage: original)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 220)
                        .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
                        .accessibilityLabel("Dein Originalfoto")
                }

                VStack(spacing: VSpacing.s) {
                    Text("Freistellen hat nicht geklappt")
                        .vFont(VFont.sheetTitle)
                        .foregroundStyle(VColor.textPrimary)
                    Text("Das Teil hebt sich nicht klar genug vom Hintergrund ab. So klappt es beim nächsten Foto:")
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textSecondary)
                }
                .multilineTextAlignment(.center)

                VStack(alignment: .leading, spacing: VSpacing.m) {
                    ForEach(tips) { tip in
                        HStack(alignment: .top, spacing: VSpacing.m) {
                            Image(systemName: tip.symbol)
                                .vFont(VFont.bodyEmphasized)
                                .foregroundStyle(VColor.actionPrimary)
                                .frame(width: 40, height: 40)
                                .background(VColor.brandSubtle, in: Circle())
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(LocalizedStringKey(tip.id))
                                    .vFont(VFont.bodyEmphasized)
                                    .foregroundStyle(VColor.textPrimary)
                                Text(tip.text)
                                    .vFont(VFont.callout)
                                    .foregroundStyle(VColor.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(VSpacing.m)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))

                VStack(spacing: VSpacing.s) {
                    VButton("Erneut fotografieren") { model.retake() }
                    VButton("Ohne Freistellen speichern", kind: .secondary) { model.continueWithoutCutout() }
                        .accessibilityHint("Das Originalfoto verwenden und Details eingeben")
                }
            }
            .padding(VSpacing.m)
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
