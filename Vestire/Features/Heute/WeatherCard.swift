import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// "Dein Tag" card on Heute (Flow-07): weather in one line plus place, and with a connected calendar
/// the next two events (P-04). `surface/warm`, radius 16, padding 12/14, 28 pt icon. Never blocks the outfit.
struct WeatherCard: View {
    let status: WeatherStatus
    /// Manually chosen place or the DWD station name.
    var placeName: String?
    /// The next events of today; empty without a calendar.
    var events: [DayEvent] = []

    var body: some View {
        HStack(alignment: .top, spacing: VSpacing.sm) {
            Image(systemName: symbolName)
                .font(.system(size: 24))
                .symbolRenderingMode(.monochrome)
                .foregroundStyle(isMuted ? VColor.textSecondary : VColor.textPrimary)
                .frame(width: 28, height: 28)
                .accessibilityHidden(true)

            VAdaptiveStack(alignment: .top, spacing: VSpacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .vFont(VFont.rowTitle)
                        .foregroundStyle(VColor.textPrimary)
                    Text(subtitle)
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !events.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(Array(events.enumerated()), id: \.element) { index, event in
                            Text("\(event.timeLabel()) \(event.title)")
                                .vFont(index == 0 ? VFont.footnote.weight(.semibold) : VFont.footnote)
                                .foregroundStyle(index == 0 ? VColor.textPrimary : VColor.textSecondary)
                                .lineLimit(2)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding(.vertical, VSpacing.sm)
        .padding(.horizontal, 14)
        .background(VColor.warm, in: RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Dein Tag: \(title), \(subtitle)" + eventsLabel)
    }

    /// ", Termine: 09:30 Team-Meeting, 18:00 Abendessen"
    private var eventsLabel: String {
        guard !events.isEmpty else { return "" }
        return ", Termine: " + events.map { "\($0.timeLabel()) \($0.title)" }.joined(separator: ", ")
    }

    private var isMuted: Bool {
        switch status {
        case .current: false
        case .off, .loading, .stale, .unavailable: true
        }
    }

    private var symbolName: String {
        switch status {
        case .off, .loading: "cloud.sun"
        case .current(let snapshot), .stale(let snapshot, _): Self.symbol(for: snapshot.context)
        case .unavailable(let error): error == .locationDenied ? "location.slash" : "icloud.slash"
        }
    }

    private var title: String {
        switch status {
        case .off: "Wetter aus"
        case .loading: "Wetter folgt"
        case .current(let snapshot), .stale(let snapshot, _): Self.headline(for: snapshot.context)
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
            [Self.hint(for: snapshot.context), placeName ?? snapshot.stationName].compactMap { $0 }.joined(separator: " · ")
        case .stale(let snapshot, let error):
            "Letzter Stand \(Self.timeLabel(snapshot.observedAt)) – \(error.shortReason)"
        case .unavailable(let error):
            error.hint
        }
    }

    nonisolated static func symbol(for weather: WeatherContext) -> String {
        if weather.isRaining || weather.laterRain(on: .now) != nil { return "cloud.rain" }
        return weather.temperatureC < OutfitEngine.jacketThresholdC ? "thermometer.low" : "sun.max"
    }

    /// "9° · Regen", "5° · Kühl", "18° · Trocken"
    static func headline(for weather: WeatherContext) -> String {
        let degrees = "\(Int(weather.temperatureC.rounded()))°"
        if weather.isRaining { return "\(degrees) · Regen" }
        return "\(degrees) · " + (weather.temperatureC < OutfitEngine.jacketThresholdC ? "Kühl" : "Trocken")
    }

    /// "Regen ab 15 Uhr" when rain is forecast, otherwise what it means for the outfit.
    static func hint(for weather: WeatherContext) -> String {
        if let laterRain = weather.laterRainLabel(on: .now) { return laterRain }
        return weather.isRaining || weather.temperatureC < OutfitEngine.jacketThresholdC ? "Jacke eingeplant" : "Leichte Schichten reichen"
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

private let previewEvents = [
    DayEvent(title: "Team-Meeting", start: .now, end: .now.addingTimeInterval(1800),
             calendarID: "arbeit", calendarTitle: "Arbeit", isAllDay: false),
    DayEvent(title: "Abendessen", start: .now.addingTimeInterval(3600), end: .now.addingTimeInterval(5400),
             calendarID: "privat", calendarTitle: "Privat", isAllDay: false),
]

private struct WeatherCardGallery: View {
    var body: some View {
        VStack(spacing: VSpacing.sm) {
            WeatherCard(status: .current(WeatherSnapshot(
                context: WeatherContext(temperatureC: 9, isRaining: true), observedAt: .now, stationName: "Goerlitz"
            )), placeName: "Görlitz", events: previewEvents)
            WeatherCard(status: .current(WeatherSnapshot(
                context: WeatherContext(temperatureC: 19, isRaining: false), observedAt: .now, stationName: "Goerlitz"
            )))
            WeatherCard(status: .current(WeatherSnapshot(
                context: WeatherContext(temperatureC: 17, isRaining: false, rainStartsAt: .now),
                observedAt: .now, stationName: "Goerlitz"
            )), placeName: "Görlitz")
            WeatherCard(status: .loading)
            WeatherCard(status: .unavailable(.locationDenied))
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { WeatherCardGallery() }
#Preview("Dark") { WeatherCardGallery().preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { WeatherCardGallery().dynamicTypeSize(.accessibility3) }
