import SwiftUI
import DesignSystem
import VestireCore

/// Step 3 · Result (Flow-13): original and cut-out side by side, plus what was recognised.
struct CutoutResultView: View {
    let model: AddItemModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                VStack(alignment: .leading, spacing: VSpacing.s) {
                    Text("Nur dein Lieblingsstück.")
                        .vFont(VFont.screenTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text("Der Hintergrund ist entfernt. Passt alles?")
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textSecondary)
                }

                HStack(alignment: .top, spacing: VSpacing.m) {
                    panel(caption: "Original", isResult: false) {
                        if let original = model.original {
                            Image(uiImage: original).resizable().scaledToFill()
                        }
                    }
                    .accessibilityLabel("Originalfoto")

                    panel(caption: "Freigestellt ✓", isResult: true) {
                        if let cutout = model.cutout {
                            Image(uiImage: cutout).resizable().scaledToFit().padding(VSpacing.sm)
                        }
                    }
                    .accessibilityLabel("Freigestelltes Teil ohne Hintergrund")
                }

                recognisedCard
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.m)
            .padding(.bottom, VSpacing.xl)
        }
        .vActionBar {
            VButton("Sieht gut aus · Weiter") { model.continueWithCutout() }
                .accessibilityHint("Freigestelltes Bild verwenden und Angaben prüfen")
            VButton("Erneut fotografieren", kind: .tertiary) { model.retake() }
        }
        .onAppear {
            AccessibilityNotification.Announcement("Freigestellt").post()
        }
    }

    private func panel<Content: View>(caption: String, isResult: Bool, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            VColor.card
                .overlay { content() }
                .frame(maxWidth: .infinity)
                .aspectRatio(169.0 / 176.0, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
            Text(caption)
                .vFont(isResult ? VFont.footnote.weight(.semibold) : VFont.footnote)
                .foregroundStyle(isResult ? VColor.textPrimary : VColor.textSecondary)
        }
        .accessibilityElement(children: .ignore)
    }

    /// "Automatisch erkannt": category · colour once the analysis is done.
    @ViewBuilder
    private var recognisedCard: some View {
        let parts = [model.suggestion.category?.label, model.suggestion.colorHex.flatMap { ColorFamily(hex: $0)?.label }]
            .compactMap { $0 }
        if model.isAnalyzing || !parts.isEmpty {
            VStack(alignment: .leading, spacing: VSpacing.s) {
                HStack(spacing: VSpacing.s) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(VColor.actionPrimary)
                        .accessibilityHidden(true)
                    Text(model.isAnalyzing && parts.isEmpty ? "Wird erkannt …" : "Automatisch erkannt")
                        .vFont(VFont.bodyEmphasized)
                        .foregroundStyle(VColor.textPrimary)
                }
                if !parts.isEmpty {
                    Text(parts.joined(separator: " · "))
                        .vFont(VFont.subheadline)
                        .foregroundStyle(VColor.textPrimary)
                }
                Text("Du kannst die Angaben im nächsten Schritt ändern.")
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
            }
            .padding(VSpacing.m)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
            .accessibilityElement(children: .combine)
            .animation(.easeOut(duration: 0.2), value: parts)
        }
    }
}

#Preview("Light") {
    NavigationStack {
        CutoutResultView(model: .preview(.result))
            .background(VColor.background)
    }
}

#Preview("Dark") {
    NavigationStack {
        CutoutResultView(model: .preview(.result))
            .background(VColor.background)
    }
    .preferredColorScheme(.dark)
}
