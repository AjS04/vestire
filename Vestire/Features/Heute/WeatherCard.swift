import SwiftUI
import DesignSystem
import VestireCore

/// Weather summary on Heute (Flow-07). Shows a neutral note until the weather service (P-03) is connected.
struct WeatherCard: View {
    let weather: WeatherContext?

    var body: some View {
        HStack(spacing: VSpacing.m) {
            Image(systemName: symbolName)
                .font(.title)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(VColor.actionPrimary)
                .frame(width: 48, height: 48)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(VFont.headline)
                    .foregroundStyle(VColor.textPrimary)
                Text(subtitle)
                    .font(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(VSpacing.m)
        .background(VColor.warm, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var symbolName: String {
        guard let weather else { return "cloud.sun" }
        if weather.isRaining { return "cloud.rain" }
        return weather.temperatureC < OutfitEngine.jacketThresholdC ? "thermometer.low" : "sun.max"
    }

    private var title: String {
        weather?.temperatureLabel ?? "Wetter folgt"
    }

    private var subtitle: String {
        guard let weather else { return "Bald passen die Vorschläge sich automatisch an das Wetter an." }
        if weather.isRaining { return "Regen erwartet – Jacke eingeplant" }
        return weather.temperatureC < OutfitEngine.jacketThresholdC ? "Kühl – Jacke eingeplant" : "Trocken und mild"
    }
}

#Preview("Light", traits: .sizeThatFitsLayout) {
    VStack(spacing: VSpacing.m) {
        WeatherCard(weather: WeatherContext(temperatureC: 9, isRaining: true))
        WeatherCard(weather: nil)
    }
    .padding()
    .background(VColor.background)
}

#Preview("Dark", traits: .sizeThatFitsLayout) {
    VStack(spacing: VSpacing.m) {
        WeatherCard(weather: WeatherContext(temperatureC: 18, isRaining: false))
        WeatherCard(weather: nil)
    }
    .padding()
    .background(VColor.background)
    .preferredColorScheme(.dark)
}
