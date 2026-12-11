import SwiftUI
import DesignSystem
import VestireCore

/// Erststart on Heute (Flow-07b/07c): replaces "Noch zu wenig im Schrank".
/// Counts down to the first outfit and shows a 3-item checklist (guidance only).
struct StarterView: View {
    let checklist: StarterChecklist
    /// "Schon erledigt" pills, e.g. "Wetter: Görlitz".
    var done: [String] = []

    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            VCard {
                VStack(alignment: .leading, spacing: VSpacing.sm) {
                    illustration
                    Text(checklist.headline)
                        .vFont(VFont.cardTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text("Vestire kombiniert nur, was du wirklich hast.")
                        .vFont(VFont.callout)
                        .foregroundStyle(VColor.textSecondary)
                }
            }

            if !done.isEmpty {
                VStack(alignment: .leading, spacing: VSpacing.s) {
                    Text("Schon erledigt")
                        .vFont(VFont.footnote.weight(.semibold))
                        .foregroundStyle(VColor.textSecondary)
                    HStack(spacing: VSpacing.s) {
                        ForEach(done, id: \.self) { label in
                            Label(label, systemImage: "checkmark")
                                .vFont(VFont.footnote.weight(.medium))
                                .foregroundStyle(VColor.textPrimary)
                                .padding(.horizontal, VSpacing.sm)
                                .frame(height: 32)
                                .background(VColor.brandSubtle, in: Capsule())
                        }
                    }
                }
            }

            VCard(padding: 0) {
                VStack(alignment: .leading, spacing: VSpacing.sm) {
                    HStack {
                        Text("Deine ersten Teile")
                            .vFont(VFont.button)
                            .foregroundStyle(VColor.textPrimary)
                        Spacer()
                        Text("\(checklist.doneCount) von \(StarterChecklist.total)")
                            .vFont(VFont.footnote.weight(.semibold))
                            .foregroundStyle(VColor.textSecondary)
                    }
                    .accessibilityElement(children: .combine)

                    ProgressBar(value: Double(checklist.doneCount) / Double(StarterChecklist.total))

                    VStack(spacing: VSpacing.xs) {
                        VChecklistRow("Ein Oberteil", hint: "Pullover, Shirt oder Bluse", state: state(0))
                        VChecklistRow("Eine Hose oder ein Rock", hint: "Was du am häufigsten trägst", state: state(1))
                        VChecklistRow("Ein Paar Schuhe", hint: "Deine Alltagsschuhe reichen", state: state(2))
                    }
                }
                .padding(.vertical, VSpacing.sm)
                .padding(.horizontal, VSpacing.m)
            }
        }
    }

    private var flags: [Bool] { [checklist.hasTop, checklist.hasBottom, checklist.hasShoes] }

    private func state(_ index: Int) -> VChecklistRow.State {
        if flags[index] { return .done }
        return flags.firstIndex(of: false) == index ? .next : .open
    }

    private var illustration: some View {
        HStack(spacing: VSpacing.l) {
            ForEach(["tshirt", "hanger", "shoe"], id: \.self) { symbol in
                Image(systemName: symbol)
                    .font(.system(size: 24, weight: .light))
                    .foregroundStyle(VColor.accentLine)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 64)
        .background(VColor.background, in: RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// 6 pt progress bar: track `border/default`, fill `action/primary`.
struct ProgressBar: View {
    let value: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(VColor.border)
                Capsule().fill(VColor.actionPrimary)
                    .frame(width: proxy.size.width * min(max(value, 0), 1))
            }
        }
        .frame(height: 6)
        .accessibilityElement()
        .accessibilityLabel("Fortschritt")
        .accessibilityValue("\(Int((value * 100).rounded())) Prozent")
    }
}

#Preview("Light · 0 von 3") {
    ScrollView { StarterView(checklist: StarterChecklist(categories: []), done: ["Wetter: Görlitz"]).padding(VSpacing.page) }
        .background(VColor.background)
}

#Preview("Dark · 2 von 3") {
    ScrollView { StarterView(checklist: StarterChecklist(categories: [.oberteil, .hose]), done: ["Wetter: Görlitz"]).padding(VSpacing.page) }
        .background(VColor.background)
        .preferredColorScheme(.dark)
}
