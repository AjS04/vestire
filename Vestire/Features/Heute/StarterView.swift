import SwiftUI
import DesignSystem
import VestireCore

/// Erststart on Heute (Flow-07b/07c): replaces "Noch zu wenig im Schrank".
/// Counts down to the first outfit and shows a 3-item checklist (guidance only).
struct StarterView: View {
    let checklist: StarterChecklist
    /// Pills for what is already set up, e.g. "Wetter: Görlitz".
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
                // Side by side when both fit, otherwise below each other.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: VSpacing.s) { donePills.fixedSize() }
                    VStack(alignment: .leading, spacing: VSpacing.s) { donePills }
                }
            }

            VCard(padding: 0) {
                VStack(alignment: .leading, spacing: VSpacing.sm) {
                    VAdaptiveStack {
                        Text("Deine ersten Teile")
                            .vFont(VFont.rowTitle)
                            .foregroundStyle(VColor.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("\(checklist.doneCount) von \(StarterChecklist.total)")
                            .vFont(VFont.footnote.weight(.semibold))
                            .foregroundStyle(VColor.textSecondary)
                    }
                    .accessibilityElement(children: .combine)

                    VStack(spacing: VSpacing.xs) {
                        ProgressBar(value: Double(checklist.doneCount) / Double(StarterChecklist.total))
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

    private var donePills: some View {
        ForEach(done, id: \.self) { label in
            HStack(spacing: VSpacing.s) {
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(VColor.actionPrimary)
                    .accessibilityHidden(true)
                Text(label)
                    .vFont(VFont.footnote.weight(.medium).limited(to: 28))
                    .foregroundStyle(VColor.textPrimary)
            }
            .padding(.horizontal, VSpacing.sm)
            .frame(minHeight: 32)
            .background(VColor.brandSubtle, in: Capsule())
            .accessibilityElement(children: .combine)
            .accessibilityValue("erledigt")
        }
    }

    private var flags: [Bool] { [checklist.hasTop, checklist.hasBottom, checklist.hasShoes] }

    private func state(_ index: Int) -> VChecklistRow.State {
        if flags[index] { return .done }
        // "Als Nächstes" only once something is done (Flow-07b shows three open rows, 07c highlights).
        guard checklist.doneCount > 0 else { return .open }
        return flags.firstIndex(of: false) == index ? .next : .open
    }

    private var illustration: some View {
        HStack(alignment: .bottom, spacing: VSpacing.m) {
            outline(.shirt).frame(width: 54, height: 43)
            outline(.trousers).frame(width: 24, height: 48)
            outline(.shoe).frame(width: 42, height: 16)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 64)
        .background(VColor.background, in: RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))
        .accessibilityHidden(true)
    }

    private func outline(_ garment: GarmentOutline) -> some View {
        garment.stroke(VColor.textSecondary, style: StrokeStyle(lineWidth: 1.2, lineJoin: .round, dash: [3, 2]))
    }
}

/// Dashed garment placeholders of the Erststart card (Flow-07b), drawn as shapes (no image assets).
private enum GarmentOutline: Shape {
    case shirt, trousers, shoe

    func path(in rect: CGRect) -> Path {
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        var path = Path()
        switch self {
        case .shirt:
            path.addLines([
                point(0.36, 0.06), point(0.22, 0.12), point(0, 0.62), point(0.14, 0.72), point(0.22, 0.5),
                point(0.22, 1), point(0.78, 1), point(0.78, 0.5), point(0.86, 0.72), point(1, 0.62),
                point(0.78, 0.12), point(0.64, 0.06),
            ])
            path.addQuadCurve(to: point(0.36, 0.06), control: point(0.5, 0.2))
        case .trousers:
            path.addLines([
                point(0.1, 0), point(0.9, 0), point(1, 1), point(0.62, 1), point(0.5, 0.32), point(0.38, 1), point(0, 1),
            ])
        case .shoe:
            path.move(to: point(0, 1))
            path.addLine(to: point(0, 0.35))
            path.addQuadCurve(to: point(0.32, 0.05), control: point(0.16, 0.3))
            path.addLine(to: point(0.62, 0.5))
            path.addQuadCurve(to: point(1, 1), control: point(1, 0.55))
        }
        path.closeSubpath()
        return path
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
    ScrollView { StarterView(checklist: StarterChecklist(categories: [.oberteil, .hose]), done: ["Farbprofil: Warmer Frühling", "Wetter: Görlitz"]).padding(VSpacing.page) }
        .background(VColor.background)
        .preferredColorScheme(.dark)
}
