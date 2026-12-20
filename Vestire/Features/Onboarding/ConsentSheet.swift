import SwiftUI
import DesignSystem

/// Consent before the first selfie (A-01, decision O1). Not in Figma; spec 5.3.
/// Without "Einwilligen" the camera is never requested.
struct ConsentSheet: View {
    let onAgree: () -> Void
    let onQuestionnaire: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// Text grows with Dynamic Type; 1 at the default size.
    @ScaledMetric(relativeTo: .callout) private var textScale: CGFloat = 1

    private let points: [(symbol: String, title: String, text: String)] = [
        ("iphone", "Nur auf deinem iPhone",
         "Das Selfie wird direkt auf dem Gerät ausgewertet und nirgendwohin hochgeladen."),
        ("trash", "Danach gelöscht",
         "Das Foto bleibt nur, solange du dein Ergebnis ansiehst, und wird danach verworfen. Gespeichert wird nur dein Farbtyp."),
        ("sparkles", "KI-Einschätzung",
         "Das Ergebnis ist eine illustrative Einschätzung, keine wissenschaftliche oder medizinische Aussage."),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.l) {
                Text("Bevor du ein Selfie machst")
                    .vFont(VFont.sheetTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                ForEach(points, id: \.title) { point in
                    HStack(alignment: .top, spacing: VSpacing.sm) {
                        Image(systemName: point.symbol)
                            .font(.system(size: 18))
                            .foregroundStyle(VColor.actionPrimary)
                            .frame(width: 20, height: 20)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(point.title)
                                .vFont(VFont.rowTitle)
                                .foregroundStyle(VColor.textPrimary)
                            Text(point.text)
                                .vFont(VFont.footnote)
                                .foregroundStyle(VColor.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.xl)
            .padding(.bottom, VSpacing.m)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: VSpacing.s) {
                VButton("Einwilligen und Kamera öffnen", action: onAgree)
                VButton("Lieber drei Fragen beantworten", kind: .tertiary, action: onQuestionnaire)
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.vertical, VSpacing.s)
            .background(VColor.card)
        }
        .presentationDetents(dynamicTypeSize.isAccessibilitySize ? [.large] : [.height(190 + 268 * textScale)])
        .presentationDragIndicator(.visible)
        .presentationBackground(VColor.card)
        .presentationCornerRadius(VRadius.sheet)
    }
}

#Preview("Light") {
    Color.clear.sheet(isPresented: .constant(true)) { ConsentSheet(onAgree: {}, onQuestionnaire: {}) }
}

#Preview("Dark") {
    Color.clear.sheet(isPresented: .constant(true)) { ConsentSheet(onAgree: {}, onQuestionnaire: {}) }
        .preferredColorScheme(.dark)
}
