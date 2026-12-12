import SwiftUI
import DesignSystem
import VestireCore

/// Flow-03a · Fragebogen (A-03): one of three questions. Answers stay when going back.
struct QuestionnaireView: View {
    /// 0…2
    let index: Int
    @Binding var questionnaire: ColorQuestionnaire
    let onNext: () -> Void
    let onSelfie: () -> Void

    var body: some View {
        OnboardingScreen {
            if index == 0 {
                OnboardingTitle(
                    title: "Lieber ohne Selfie?",
                    intro: "Drei kurze Fragen reichen für eine erste Einschätzung deiner Farben."
                )
            }
            Text(ColorQuestionnaire.questions[index])
                .vFont(VFont.cardTitle)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            choices
            Text("Frage \(index + 1) von 3. Auch dieses Ergebnis ist eine illustrative Einschätzung, keine wissenschaftliche Analyse.")
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
        }
        .vActionBar {
            VButton(index < 2 ? "Weiter" : "Ergebnis ansehen", action: onNext)
                .disabled(!isAnswered)
            VButton("Doch lieber ein Selfie", kind: .tertiary, action: onSelfie)
        }
    }

    @ViewBuilder
    private var choices: some View {
        switch index {
        case 0:
            VChoiceList(selection: $questionnaire.veins, options: ColorQuestionnaire.Veins.allCases.map { ($0, $0.label) })
        case 1:
            VChoiceList(selection: $questionnaire.jewellery, options: ColorQuestionnaire.Jewellery.allCases.map { ($0, $0.label) })
        default:
            VChoiceList(selection: $questionnaire.contrast, options: ColorQuestionnaire.Contrast.allCases.map { ($0, $0.label) })
        }
    }

    private var isAnswered: Bool {
        switch index {
        case 0: questionnaire.veins != nil
        case 1: questionnaire.jewellery != nil
        default: questionnaire.contrast != nil
        }
    }
}

private struct QuestionnairePreview: View {
    let index: Int
    @State var questionnaire = ColorQuestionnaire(veins: .greenish)

    var body: some View {
        QuestionnaireView(index: index, questionnaire: $questionnaire, onNext: {}, onSelfie: {})
    }
}

#Preview("Light · Frage 1") { QuestionnairePreview(index: 0) }
#Preview("Dark · Frage 3") { QuestionnairePreview(index: 2).preferredColorScheme(.dark) }
