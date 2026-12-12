import SwiftUI
import DesignSystem
import VestireCore

/// Turns the engine's short reason chips into interactive reasons with an explanation
/// (Heute-Begründung). Presentation only — the engine decides; this only words it.
enum OutfitReasons {
    static func make(for suggestion: OutfitSuggestion, request: OutfitRequest) -> [OutfitReason] {
        var reasons: [OutfitReason] = []
        let hasJacket = suggestion.items.contains { $0.category == .jacke }

        if let weather = request.weather {
            let temperature = "\(Int(weather.temperatureC.rounded()))°"
            let laterRain = request.laterRainLabel
            let explanation: String
            if weather.isRaining {
                explanation = hasJacket
                    ? "Bei \(temperature) soll es regnen – die Jacke hält dich trocken."
                    : "Bei \(temperature) soll es regnen – nimm am besten eine Jacke mit."
            } else if let laterRain {
                explanation = hasJacket
                    ? "Noch ist es trocken, aber \(laterRain) ist angesagt – die Jacke hält dich trocken."
                    : "Noch ist es trocken, aber \(laterRain) ist angesagt – nimm am besten eine Jacke mit."
            } else if weather.temperatureC < OutfitEngine.jacketThresholdC {
                explanation = hasJacket
                    ? "Mit \(temperature) wird es kühl – die Jacke hält dich warm."
                    : "Mit \(temperature) wird es kühl – zieh dir etwas Warmes drüber."
            } else {
                explanation = "\(temperature) und trocken – ohne Jacke bist du gut angezogen."
            }
            reasons.append(OutfitReason(
                id: "wetter",
                title: [temperature, weather.isRaining ? "Regen" : laterRain].compactMap { $0 }.joined(separator: " · "),
                systemImage: WeatherCard.symbol(for: weather),
                explanation: explanation
            ))
        }

        let seasonChip = "Passt zum \(request.season.label)"
        if suggestion.reasons.contains(seasonChip) {
            reasons.append(OutfitReason(
                id: "saison",
                title: seasonChip,
                systemImage: "leaf",
                explanation: "Alle Teile hast du für den \(request.season.label) markiert."
            ))
        }

        if suggestion.reasons.contains("In deinen Farben") {
            reasons.append(OutfitReason(
                id: "farben",
                title: "In deinen Farben",
                systemImage: "paintpalette",
                explanation: "Die meisten Teile liegen in deinem Farbprofil."
            ))
        }

        if let occasion = request.occasion, !occasion.isEmpty {
            reasons.append(OutfitReason(
                id: "termin",
                title: "Termin: \(occasion)",
                systemImage: "calendar",
                explanation: "Heute steht „\(occasion)“ an – das Outfit passt dazu."
            ))
        }
        return reasons
    }
}

/// Flow-07.1 "Warum dieses Outfit?" — for now a simple sheet listing all reasons.
struct AllReasonsSheet: View {
    let title: String
    let sentence: String
    let reasons: [OutfitReason]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: VSpacing.m) {
                    Text(title)
                        .vFont(VFont.sheetTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text(sentence)
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textSecondary)

                    if reasons.isEmpty {
                        Text("Ohne Wetter und Farbprofil wählt Vestire eine ausgewogene Kombination aus deinem Schrank.")
                            .vFont(VFont.body)
                            .foregroundStyle(VColor.textPrimary)
                    } else {
                        VListGroup(bordered: true) {
                            ForEach(reasons) { reason in
                                HStack(alignment: .top, spacing: VSpacing.sm) {
                                    Image(systemName: reason.systemImage)
                                        .font(.system(size: 18))
                                        .foregroundStyle(VColor.actionPrimary)
                                        .frame(width: 20)
                                        .accessibilityHidden(true)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(reason.title)
                                            .vFont(VFont.rowTitle)
                                            .foregroundStyle(VColor.textPrimary)
                                        Text(reason.explanation)
                                            .vFont(VFont.subheadline)
                                            .foregroundStyle(VColor.textSecondary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(.horizontal, VSpacing.m)
                                .padding(.vertical, VSpacing.sm)
                                .accessibilityElement(children: .combine)
                            }
                        }
                    }
                }
                .padding(.horizontal, VSpacing.page)
                .padding(.vertical, VSpacing.m)
            }
            .background(VColor.background)
            .navigationTitle("Warum dieses Outfit?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

#Preview("Light") {
    Color.clear.sheet(isPresented: .constant(true)) {
        AllReasonsSheet(title: "Bereit für den Regen", sentence: "Für 9 °C und Regen: Regenjacke, Pullover und Jeans.",
                        reasons: OutfitReason.previewList)
    }
}

#Preview("Dark") {
    Color.clear.sheet(isPresented: .constant(true)) {
        AllReasonsSheet(title: "Bereit für den Regen", sentence: "Für 9 °C und Regen: Regenjacke, Pullover und Jeans.",
                        reasons: OutfitReason.previewList)
    }
    .preferredColorScheme(.dark)
}

extension OutfitReason {
    static let previewList = [
        OutfitReason(id: "wetter", title: "9° · Regen", systemImage: "cloud.rain",
                     explanation: "Bei 9° soll es regnen – die Jacke hält dich trocken."),
        OutfitReason(id: "saison", title: "Passt zum Winter", systemImage: "leaf",
                     explanation: "Alle Teile hast du für den Winter markiert."),
    ]
}
