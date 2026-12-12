import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// Flow-02 · Dein Alltag. Connects the weather; the calendar follows with P-04 (decision O3).
struct EverydayView: View {
    let onContinue: () -> Void

    @Environment(WeatherModel.self) private var weather
    @State private var connecting: Task<Void, Never>?

    var body: some View {
        OnboardingScreen {
            OnboardingTitle(
                title: "Dein Tag. Dein Outfit.",
                intro: "Nicht nur schön. Sondern passend zu dem, was du vorhast."
            )
            CoatIllustration().frame(height: 136)
            weatherCard
            calendar
            VPrivacyLine("Wetter und Kalender sind optional. Du entscheidest, welche Daten Vestire nutzen darf.")
        }
        .vActionBar {
            VButton(connecting == nil ? "Meinen Alltag verbinden" : "Wird verbunden …", action: connect)
                .disabled(connecting != nil)
                .accessibilityHint("Fragt nach deinem ungefähren Standort für das Wetter.")
            VButton("Vorerst überspringen", kind: .tertiary, action: skip)
        }
        .onDisappear(perform: stopWaiting)
    }

    // MARK: - Actions

    private func connect() {
        connecting = Task {
            await weather.connect()
            guard !Task.isCancelled else { return }
            connecting = nil
            onContinue()
        }
    }

    /// Switches the weather off, so Heute doesn't ask for the location right after "überspringen".
    /// Weather that already works (e.g. the flow is shown again) stays on.
    private func skip() {
        stopWaiting()
        if weather.displayStatus.context == nil { weather.setEnabled(false) }
        onContinue()
    }

    private func stopWaiting() {
        connecting?.cancel()
        connecting = nil
    }

    // MARK: - Weather

    private var weatherCard: some View {
        let live = weather.displayStatus.context
        return HStack(spacing: VSpacing.m) {
            Image(systemName: live.map(WeatherCard.symbol) ?? "cloud.sun")
                .font(.system(size: 28))
                .foregroundStyle(live == nil ? VColor.textSecondary : VColor.textPrimary)
                .frame(width: 32, height: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(live.map(headline) ?? "17° · Berlin")
                    .vFont(VFont.bodyEmphasized)
                Text(live.map(WeatherCard.hint) ?? "Teils bewölkt · Nachmittags Regen")
                    .vFont(VFont.footnote)
            }
            // The example stays grey until real data is there.
            .foregroundStyle(live == nil ? VColor.textSecondary : VColor.textPrimary)
            Spacer(minLength: 0)
        }
        .padding(VSpacing.m)
        .background(VColor.warm, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(live == nil ? "Beispiel für das Wetter: 17 Grad in Berlin, nachmittags Regen" : "Dein Wetter")
        .accessibilityValue(live.map { "\(headline($0)), \(WeatherCard.hint(for: $0))" } ?? "")
    }

    private func headline(_ context: WeatherContext) -> String {
        guard let place = weather.placeName else { return WeatherCard.headline(for: context) }
        return "\(Int(context.temperatureC.rounded()))° · \(place)"
    }

    // MARK: - Calendar

    private var calendar: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            VAdaptiveStack {
                Text(HeuteView.dateLabel(.now).uppercased())
                    .vFont(VFont.footnote.weight(.semibold))
                    .foregroundStyle(VColor.textSecondary)
                    .accessibilityLabel(HeuteView.dateLabel(.now))
                    .frame(maxWidth: .infinity, alignment: .leading)
                VPill("Beispiel · Kalender folgt")
            }
            appointment("09:30", "Team-Meeting", "Arbeit · Entspannt elegant")
            appointment("18:00", "Abendessen", "Privat · Entspannt ausgehen")
        }
    }

    private func appointment(_ time: String, _ title: String, _ context: String) -> some View {
        HStack(spacing: VSpacing.sm) {
            VAdaptiveStack(spacing: VSpacing.m) {
                Text(time)
                    .vFont(VFont.bodyEmphasized.weight(.semibold))
                    .monospacedDigit()
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).vFont(VFont.bodyEmphasized)
                    Text(context)
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Image(systemName: "calendar")
                .font(.system(size: 18))
                .frame(width: 20)
                .accessibilityHidden(true)
        }
        .foregroundStyle(VColor.textPrimary)
        .padding(VSpacing.sm)
        .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

#Preview("Light · Beispiel") {
    EverydayView {}.environment(WeatherModel.preview(.loading))
}

#Preview("Dark · verbunden") {
    EverydayView {}
        .environment(WeatherModel.preview(.current(WeatherSnapshot(
            context: WeatherContext(temperatureC: 9, isRaining: false, rainStartsAt: .now),
            observedAt: .now, stationName: "Goerlitz"
        ))))
        .preferredColorScheme(.dark)
}
