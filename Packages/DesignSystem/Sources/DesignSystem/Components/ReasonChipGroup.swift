import SwiftUI

/// One reason why an outfit was suggested, with a longer explanation.
public struct OutfitReason: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let systemImage: String
    public let explanation: String

    public init(id: String, title: String, systemImage: String, explanation: String) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
        self.explanation = explanation
    }
}

/// Figma "Components v2" → Heute-Begründung (`92:91`).
/// Interactive reason chips (only the selected one has an icon, a check); the selected chip's explanation shows in a box below.
/// The first reason is selected by default.
public struct ReasonChipGroup: View {
    private let reasons: [OutfitReason]
    @State private var selectedID: String?

    public init(_ reasons: [OutfitReason]) {
        self.reasons = reasons
    }

    private var selected: OutfitReason? {
        reasons.first { $0.id == selectedID } ?? reasons.first
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            ScrollView(.horizontal) {
                HStack(spacing: VSpacing.s) {
                    ForEach(reasons) { reason in
                        chip(reason, isSelected: reason.id == selected?.id)
                    }
                }
                .padding(1) // keeps the 1.5 pt stroke unclipped
            }
            .scrollIndicators(.hidden)

            if let selected {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(VColor.textSecondary)
                        .frame(width: 18, height: 18)
                        .accessibilityHidden(true)
                    Text(selected.explanation)
                        .vFont(VFont.subheadline)
                        .foregroundStyle(VColor.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(VSpacing.sm)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(VColor.background, in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
                .id(selected.id)
                .transition(.opacity)
            }
        }
        .vAnimation(.easeOut(duration: 0.15), value: selectedID)
    }

    private func chip(_ reason: OutfitReason, isSelected: Bool) -> some View {
        Button {
            selectedID = reason.id
        } label: {
            HStack(spacing: 6) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(VColor.actionPrimary)
                        .frame(width: 16, height: 16)
                        .accessibilityHidden(true)
                }
                Text(reason.title)
                    .vFont(VFont.chip)
                    .lineLimit(1)
            }
            .foregroundStyle(VColor.textPrimary)
            .padding(.horizontal, 14)
            .frame(minHeight: VSize.minTouchTarget)
            .background(isSelected ? VColor.brandSubtle : VColor.card, in: Capsule())
            .overlay {
                Capsule().strokeBorder(isSelected ? VColor.actionPrimary : VColor.controlBorder, lineWidth: 1.5)
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Zeigt die Erklärung")
    }
}

extension OutfitReason {
    static let previewReasons: [OutfitReason] = [
        OutfitReason(id: "wetter", title: "Regen ab 15 Uhr", systemImage: "cloud.rain",
                     explanation: "Ab dem Nachmittag regnet es – die Jacke hält dich trocken."),
        OutfitReason(id: "farben", title: "Farben passen", systemImage: "paintpalette",
                     explanation: "Blau und Beige ergänzen sich ruhig."),
        OutfitReason(id: "selten", title: "Lange nicht getragen", systemImage: "clock",
                     explanation: "Die Hose hattest du seit drei Wochen nicht an."),
    ]
}

#Preview("Light") {
    ReasonChipGroup(OutfitReason.previewReasons).padding(VSpacing.page).background(VColor.card)
}

#Preview("Dark") {
    ReasonChipGroup(OutfitReason.previewReasons).padding(VSpacing.page).background(VColor.card)
        .preferredColorScheme(.dark)
}
