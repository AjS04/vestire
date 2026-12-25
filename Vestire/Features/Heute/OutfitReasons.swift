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
            let temperature = degrees(weather)
            reasons.append(OutfitReason(
                id: "wetter",
                title: [temperature, weather.isRaining ? weather.precipitationLabel : request.laterRainLabel].compactMap { $0 }.joined(separator: " · "),
                systemImage: WeatherCard.symbol(for: weather),
                explanation: weatherExplanation(weather, request: request, hasJacket: hasJacket)
            ))
        }

        let seasonChip = "Passt zum \(request.season.label)"
        if suggestion.reasons.contains(seasonChip) {
            reasons.append(OutfitReason(
                id: "saison",
                title: seasonChip,
                systemImage: "leaf",
                explanation: "Alle Kleidungsstücke hast du für den \(request.season.label) markiert."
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
                // The appointment explains the day; it doesn't choose the items (no formality in v1).
                explanation: "Heute steht „\(occasion)“ in deinem Kalender."
            ))
        }
        return reasons
    }

    /// Rows of "Warum dieses Outfit?" (Flow-07.1). Only what is known about this outfit.
    static func why(
        for items: [EngineItem], request: OutfitRequest, colorType: ColorType?, unworn: UnwornItem?
    ) -> [WhyReason] {
        var rows: [WhyReason] = []
        if let weather = request.weather {
            let hasJacket = items.contains { $0.category == .jacke }
            rows.append(WhyReason(
                kind: .weather,
                systemImage: WeatherCard.symbol(for: weather),
                headline: "\(degrees(weather)), \(weather.isRaining ? weather.precipitationLabel : request.laterRainLabel ?? "trocken")",
                text: weatherExplanation(weather, request: request, hasJacket: hasJacket)
            ))
        }
        // From the calendar (P-04).
        if let occasion = request.occasion, !occasion.isEmpty {
            rows.append(WhyReason(
                kind: .occasion, systemImage: "calendar", headline: occasion,
                text: "Heute steht „\(occasion)“ in deinem Kalender."
            ))
        }
        if let colorType, let text = ColorHarmony(items: items, type: colorType).paletteReason {
            var swatches: [String] = []
            for hex in items.map(\.colorHex) where !swatches.contains(hex) { swatches.append(hex) }
            rows.append(WhyReason(
                kind: .colors, systemImage: "camera.filters", headline: colorType.displayName, text: text, swatches: swatches
            ))
        }
        if let unworn {
            rows.append(WhyReason(
                kind: .variety, systemImage: "arrow.triangle.2.circlepath", headline: unworn.text,
                text: "Vestire vermeidet Teile, die du gerade erst getragen hast."
            ))
        }
        return rows
    }

    /// "3 Teile"
    static func countLabel(_ count: Int) -> String { count == 1 ? "1 Teil" : "\(count) Teile" }

    /// "17° ohne Regen", "9° mit Regen", "17°, Regen ab 15 Uhr"; `nil` without weather.
    static func weatherNote(_ request: OutfitRequest) -> String? {
        request.weather.map { weather in
            if weather.isRaining { return "\(degrees(weather)) mit \(weather.precipitationLabel)" }
            return request.laterRainLabel.map { "\(degrees(weather)), \($0)" } ?? "\(degrees(weather)) ohne Regen"
        }
    }

    private static func degrees(_ weather: WeatherContext) -> String { "\(Int(weather.temperatureC.rounded()))°" }

    private static func weatherExplanation(_ weather: WeatherContext, request: OutfitRequest, hasJacket: Bool) -> String {
        let temperature = degrees(weather)
        if weather.isSnowing {
            return hasJacket
                ? "Bei \(temperature) soll es schneien – die Jacke hält dich warm und trocken."
                : "Bei \(temperature) soll es schneien – nimm am besten eine Jacke mit."
        }
        if weather.isRaining {
            return hasJacket
                ? "Bei \(temperature) soll es regnen – die Jacke hält dich trocken."
                : "Bei \(temperature) soll es regnen – nimm am besten eine Jacke mit."
        }
        if let laterRain = request.laterRainLabel {
            return hasJacket
                ? "Noch ist es trocken, aber \(laterRain) ist angesagt – die Jacke hält dich trocken."
                : "Noch ist es trocken, aber \(laterRain) ist angesagt – nimm am besten eine Jacke mit."
        }
        if weather.temperatureC < OutfitEngine.jacketThresholdC {
            return hasJacket
                ? "Mit \(temperature) wird es kühl – die Jacke hält dich warm."
                : "Mit \(temperature) wird es kühl – zieh dir etwas Warmes drüber."
        }
        return hasJacket
            ? "\(temperature) und trocken – die Jacke kannst du auch weglassen."
            : "\(temperature) und trocken – ohne Jacke bist du gut angezogen."
    }
}

extension OutfitReason {
    static let previewList = [
        OutfitReason(id: "wetter", title: "9° · Regen", systemImage: "cloud.rain",
                     explanation: "Bei 9° soll es regnen – die Jacke hält dich trocken."),
        OutfitReason(id: "saison", title: "Passt zum Winter", systemImage: "leaf",
                     explanation: "Alle Kleidungsstücke hast du für den Winter markiert."),
    ]
}
