import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// Weather summary on Heute (Flow-07). Never blocks the outfit: without weather it shows a note.
struct WeatherCard: View {
    let status: WeatherStatus

    var body: some View {
        HStack(spacing: VSpacing.m) {
            Image(systemName: symbolName)
                .font(.title)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(isMuted ? VColor.textSecondary : VColor.actionPrimary)
                .frame(width: 48, height: 48)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .vFont(VFont.bodyEmphasized)
                    .foregroundStyle(VColor.textPrimary)
                Text(subtitle)
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(VSpacing.m)
        .background(VColor.warm, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var isMuted: Bool {
        switch status {
        case .current: false
        case .off, .loading, .stale, .unavailable: true
        }
    }

    private var symbolName: String {
        switch status {
        case .off: "cloud.sun"
        case .loading: "cloud.sun"
        case .current(let snapshot), .stale(let snapshot, _): Self.symbol(for: snapshot.context)
        case .unavailable(let error): error == .locationDenied ? "location.slash" : "icloud.slash"
        }
    }

    private var title: String {
        switch status {
        case .off: "Wetter aus"
        case .loading: "Wetter folgt"
        case .current(let snapshot), .stale(let snapshot, _): snapshot.context.temperatureLabel
        case .unavailable: "Wetter nicht verfügbar"
        }
    }

    private var subtitle: String {
        switch status {
        case .off:
            "Vorschläge ohne Wetter. Einschalten kannst du es im Profil."
        case .loading:
            "Dein Outfit steht schon – das Wetter kommt gleich dazu."
        case .current(let snapshot):
            Self.description(for: snapshot.context)
        case .stale(let snapshot, let error):
            "Letzter Stand \(Self.timeLabel(snapshot.observedAt)) – \(error.shortReason)"
        case .unavailable(let error):
            error.hint
        }
    }

    static func symbol(for weather: WeatherContext) -> String {
        if weather.isRaining { return "cloud.rain" }
        return weather.temperatureC < OutfitEngine.jacketThresholdC ? "thermometer.low" : "sun.max"
    }

    static func description(for weather: WeatherContext) -> String {
        if weather.isRaining { return "Regen erwartet – Jacke eingeplant" }
        return weather.temperatureC < OutfitEngine.jacketThresholdC ? "Kühl – Jacke eingeplant" : "Trocken und mild"
    }

    /// "von 08:10 Uhr" or "von gestern, 18:00 Uhr"
    static func timeLabel(_ date: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        let time = date.formatted(.dateTime.hour().minute().locale(Locale(identifier: "de_DE")))
        return calendar.isDate(date, inSameDayAs: now) ? "von \(time) Uhr" : "von gestern, \(time) Uhr"
    }
}

extension WeatherError {
    /// Short reason after "Letzter Stand …".
    var shortReason: String {
        switch self {
        case .offline: "keine Verbindung"
        case .timedOut: "Netz zu langsam"
        case .locationDenied: "Standort nicht erlaubt"
        case .locationUnavailable: "Standort nicht gefunden"
        case .invalidResponse: "Wetterdienst nicht erreichbar"
        }
    }

    /// Full hint when nothing is cached.
    var hint: String {
        switch self {
        case .locationDenied: "Standort nicht erlaubt. Im Profil kannst du einen Ort wählen."
        case .locationUnavailable: "Standort nicht gefunden. Im Profil kannst du einen Ort wählen."
        case .offline: "Keine Verbindung. Dein Outfit funktioniert trotzdem."
        case .timedOut: "Das Netz ist gerade zu langsam. Dein Outfit funktioniert trotzdem."
        case .invalidResponse: "Der Wetterdienst antwortet nicht. Dein Outfit funktioniert trotzdem."
        }
    }
}

private enum PreviewWeather {
    static let rainy = WeatherSnapshot(
        context: WeatherContext(temperatureC: 9, isRaining: true),
        observedAt: .now.addingTimeInterval(-2 * 3600),
        stationName: "Goerlitz"
    )
    static let mild = WeatherSnapshot(
        context: WeatherContext(temperatureC: 18, isRaining: false),
        observedAt: .now,
        stationName: "Goerlitz"
    )
    static let all: [WeatherStatus] = [
        .current(rainy),
        .current(mild),
        .stale(rainy, .offline),
        .loading,
        .unavailable(.locationDenied),
        .off,
    ]
}

#Preview("Light", traits: .sizeThatFitsLayout) {
    VStack(spacing: VSpacing.m) {
        ForEach(PreviewWeather.all, id: \.self) { WeatherCard(status: $0) }
    }
    .padding()
    .background(VColor.background)
}

#Preview("Dark", traits: .sizeThatFitsLayout) {
    VStack(spacing: VSpacing.m) {
        ForEach(PreviewWeather.all, id: \.self) { WeatherCard(status: $0) }
    }
    .padding()
    .background(VColor.background)
    .preferredColorScheme(.dark)
}
