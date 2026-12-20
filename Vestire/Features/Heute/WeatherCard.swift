import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// "Dein Tag" card on Heute (Flow-07): weather in one line plus place, and with a connected calendar
/// the next two events (P-04). `surface/warm`, radius 16, padding 12/16, 28 pt icon. Never blocks the outfit.
struct WeatherCard: View {
    let status: WeatherStatus
    /// Manually chosen place or the DWD station name.
    var placeName: String?
    /// The next events of today; empty without a calendar.
    var events: [DayEvent] = []
    /// Shown reading is older than 3 h or the last request failed offline (`WeatherFreshness`).
    var isOutdated = false
    /// "Erneut versuchen" after a failed request; `nil` hides the button.
    var onRetry: (() -> Void)?
    /// Counts appearances and fresh readings; each change bounces the icon once (#116).
    @State private var bounce = 0

    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            summary
            if let onRetry, showsRetry {
                VTextButton("Erneut versuchen", style: VFont.footnote.weight(.semibold), action: onRetry)
                    .padding(.leading, 28 + VSpacing.sm)
                    .accessibilityHint("Lädt das Wetter neu.")
            }
        }
        .padding(.vertical, VSpacing.sm)
        .padding(.horizontal, VSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(VColor.warm, in: RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))
    }

    private var summary: some View {
        HStack(alignment: .top, spacing: VSpacing.sm) {
            Image(systemName: symbolName)
                .font(.system(size: 24))
                .symbolRenderingMode(.monochrome)
                .foregroundStyle(isMuted ? VColor.textSecondary : VColor.textPrimary)
                .frame(width: 28, height: 28)
                .vSymbolBounce(value: bounce)
                .accessibilityHidden(true)
                .onAppear { bounce += 1 }
                .onChange(of: status) {
                    if case .current = status { bounce += 1 }
                }

            VAdaptiveStack(alignment: .top, spacing: VSpacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .vFont(VFont.rowTitle)
                        .foregroundStyle(VColor.textPrimary)
                    Text(subtitle)
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if let stand {
                        HStack(spacing: VSpacing.s) {
                            Text(stand)
                                .vFont(VFont.footnote)
                                .foregroundStyle(VColor.textSecondary)
                            if isOutdated { VPill("veraltet") }
                        }
                        .padding(.top, 2)
                    }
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
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Dein Tag: \(title), \(subtitle)" + standLabel + eventsLabel)
    }

    /// "Stand: 08:10 Uhr" when the reading is old or refreshing failed; nothing for a fresh reading.
    private var stand: String? {
        switch status {
        case .stale(let snapshot, _): "Stand: \(Self.timeLabel(snapshot.observedAt))"
        case .current(let snapshot) where isOutdated: "Stand: \(Self.timeLabel(snapshot.observedAt))"
        case .current, .off, .loading, .unavailable: nil
        }
    }

    private var standLabel: String {
        guard let stand else { return "" }
        return ", \(stand)" + (isOutdated ? ", veraltet" : "")
    }

    /// Retrying helps after a network problem, not when the location is missing (that is fixed in Profil).
    private var showsRetry: Bool {
        switch status {
        case .stale: true
        case .unavailable(let error): error != .locationDenied && error != .locationUnavailable
        case .current, .off, .loading: false
        }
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
        case .stale(_, let error):
            "Aktualisieren hat nicht geklappt: \(error.shortReason)."
        case .unavailable(let error):
            error.hint
        }
    }

    nonisolated static func symbol(for weather: WeatherContext) -> String {
        if weather.isSnowing { return "cloud.snow" }
        if weather.isRaining || weather.laterRain(on: .now) != nil { return "cloud.rain" }
        return weather.temperatureC < OutfitEngine.jacketThresholdC ? "thermometer.low" : "sun.max"
    }

    /// "9° · Regen", "0° · Schnee", "5° · Kühl", "18° · Trocken"
    static func headline(for weather: WeatherContext) -> String {
        let degrees = "\(Int(weather.temperatureC.rounded()))°"
        if weather.isRaining { return "\(degrees) · \(weather.precipitationLabel)" }
        return "\(degrees) · " + (weather.temperatureC < OutfitEngine.jacketThresholdC ? "Kühl" : "Trocken")
    }

    /// "Regen ab 15 Uhr" when rain is forecast, otherwise what it means for the outfit.
    static func hint(for weather: WeatherContext) -> String {
        if let laterRain = weather.laterRainLabel(on: .now) { return laterRain }
        return weather.isRaining || weather.temperatureC < OutfitEngine.jacketThresholdC ? "Jacke eingeplant" : "Leichte Schichten reichen"
    }

    /// "08:10 Uhr" today, otherwise "gestern, 18:00 Uhr" or "12.12., 18:00 Uhr"
    static func timeLabel(_ date: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        let time = date.formatted(.dateTime.hour().minute().locale(Locale(identifier: "de_DE")))
        if calendar.isDate(date, inSameDayAs: now) { return "\(time) Uhr" }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(date, inSameDayAs: yesterday) {
            return "gestern, \(time) Uhr"
        }
        let day = date.formatted(.dateTime.day().month(.twoDigits).locale(Locale(identifier: "de_DE")))
        return "\(day), \(time) Uhr"
    }
}

extension WeatherError {
    /// Short reason after "Aktualisieren hat nicht geklappt:".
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
                context: WeatherContext(temperatureC: 0, isRaining: true, isSnowing: true), observedAt: .now, stationName: "Goerlitz"
            )), placeName: "Görlitz")
            WeatherCard(status: .current(WeatherSnapshot(
                context: WeatherContext(temperatureC: 17, isRaining: false, rainStartsAt: .now),
                observedAt: .now, stationName: "Goerlitz"
            )), placeName: "Görlitz")
            WeatherCard(status: .loading)
            WeatherCard(status: .stale(WeatherSnapshot(
                context: WeatherContext(temperatureC: 9, isRaining: true),
                observedAt: .now.addingTimeInterval(-4 * 3600), stationName: "Goerlitz"
            ), .offline), isOutdated: true, onRetry: {})
            WeatherCard(status: .unavailable(.offline), onRetry: {})
            WeatherCard(status: .unavailable(.locationDenied))
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { WeatherCardGallery() }
#Preview("Dark") { WeatherCardGallery().preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { WeatherCardGallery().dynamicTypeSize(.accessibility3) }
