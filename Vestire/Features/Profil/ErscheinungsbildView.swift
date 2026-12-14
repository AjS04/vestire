import SwiftUI
import DesignSystem
import VestireServices

/// Flow-23 · Erscheinungsbild (P-05): System / Hell / Dunkel for the whole app, and which of the
/// iPhone's reading settings are on. Those are read-only (R7), and there is no language section (R6).
struct ErscheinungsbildView: View {
    @AppStorage(AppearanceSetting.key) private var appearance = AppearanceSetting.system
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.l) {
                Text("So fühlt sich Vestire an.")
                    .vFont(VFont.screenTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: VSpacing.m) {
                    choice
                    previews
                    note("„System“ folgt der Darstellung deines iPhones. Deine Auswahl gilt für die ganze App.")
                }
                readability
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.m)
            .padding(.bottom, VSpacing.xl)
        }
        .background(VColor.background)
        .navigationTitle("Erscheinungsbild")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }

    // MARK: - Choice

    private var choice: some View {
        VAdaptiveStack(spacing: VSpacing.s) {
            ForEach(AppearanceSetting.allCases, id: \.self) { option in
                CategoryChip(LocalizedStringKey(option.label), isSelected: appearance == option) { appearance = option }
                    .overlay { Capsule().strokeBorder(VColor.controlBorder, lineWidth: 1).allowsHitTesting(false) }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Darstellung")
    }

    private var previews: some View {
        HStack(spacing: VSpacing.m) {
            AppearancePreview(option: .light, isSelected: appearance == .light)
            AppearancePreview(option: .dark, isSelected: appearance == .dark)
        }
    }

    // MARK: - Reading settings of iOS

    private var readability: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Text("LESBARKEIT")
                .vFont(VFont.footnote.weight(.semibold))
                .foregroundStyle(VColor.textSecondary)
                // VoiceOver should not spell the capitals.
                .accessibilityLabel("Lesbarkeit")
                .accessibilityAddTraits(.isHeader)
            VListGroup {
                VListRow("Textgröße", value: textSize)
                VListRow("Kontrast erhöhen", value: contrast == .increased ? "An" : "Aus")
                VListRow("Bewegung reduzieren", value: reduceMotion ? "An" : "Aus")
            }
            note("Vestire unterstützt die Textgröße und Bedienungshilfen deines iPhones. Du änderst sie in den iOS-Einstellungen unter „Bedienungshilfen“.")
            VButton("iOS-Einstellungen öffnen", kind: .secondary) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .padding(.top, VSpacing.s)
        }
    }

    /// `large` is what iOS starts with.
    private var textSize: String {
        if dynamicTypeSize == .large { return "Systemstandard" }
        return dynamicTypeSize < .large ? "Kleiner" : "Größer"
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .vFont(VFont.footnote)
            .foregroundStyle(VColor.textSecondary)
    }
}

/// A small Heute screen in Light or Dark. A picture, not a control: the chips above choose.
private struct AppearancePreview: View {
    let option: AppearanceSetting
    let isSelected: Bool

    private var caption: String { isSelected ? "\(option.label) · ausgewählt" : option.label }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: VRadius.group, style: .continuous)

        VStack(alignment: .leading, spacing: VSpacing.s) {
            // A miniature, so its texts grow only a little.
            Text("Guten Morgen")
                .vFont(VFont.chip.weight(.semibold).limited(to: 17))
                .foregroundStyle(VColor.textPrimary)
            WardrobeIllustration()
                .frame(height: 118)
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(VColor.actionPrimary)
                .frame(height: 20)
            Text(caption)
                .vFont(VFont.footnote.limited(to: 17))
                .foregroundStyle(VColor.textPrimary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(VSpacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(VColor.background, in: shape)
        .environment(\.colorScheme, option == .dark ? .dark : .light)
        // The outline belongs to the page around the preview.
        .overlay { shape.strokeBorder(isSelected ? VColor.actionPrimary : VColor.border, lineWidth: isSelected ? 2 : 1) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Vorschau: Vestire in \(option.label)" + (isSelected ? ", ausgewählt" : ""))
        .accessibilityAddTraits(.isImage)
    }
}

#Preview("Light") { NavigationStack { ErscheinungsbildView() } }
#Preview("Dark") { NavigationStack { ErscheinungsbildView() }.preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { NavigationStack { ErscheinungsbildView() }.dynamicTypeSize(.accessibility5) }
