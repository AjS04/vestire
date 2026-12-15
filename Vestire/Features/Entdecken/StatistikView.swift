import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

/// Statistik (Flow-20, E-02; empty state Flow-20a, E-03): what was worn in the last 30 days.
/// No prices and no comparison with other people on purpose.
struct StatistikView: View {
    /// Switches to the Heute tab.
    let onShowToday: () -> Void

    @Query(filter: ClothingItem.activeFilter) private var wardrobe: [ClothingItem]
    @Query private var wearLogs: [WearLog]
    @Environment(WeatherModel.self) private var weather
    @Environment(ColorProfileModel.self) private var colorProfile
    @Environment(CalendarModel.self) private var calendar
    @Environment(TodayModel.self) private var today
    /// The item for "Neu kombinieren".
    @State private var combined: UUID?

    var body: some View {
        // Read here, so the period moves on at midnight.
        let _ = today.now
        let items = wardrobe.map(\.engineItem)
        let stats = WardrobeStats(records: wearLogs.map(\.record), activeItems: items)

        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                Text("Mehr getragen.")
                    .vFont(VFont.screenTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                VAdaptiveStack(alignment: .firstTextBaseline) {
                    Text("Letzte 30 Tage")
                        .vFont(VFont.subheadline.weight(.semibold))
                        .foregroundStyle(VColor.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(Self.periodLabel(stats))
                        .vFont(VFont.caption)
                        .foregroundStyle(VColor.textSecondary)
                }
                if stats.hasEnoughEntries {
                    statistics(stats, items: items)
                } else {
                    empty(stats)
                }
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.s)
            .padding(.bottom, VSpacing.xl)
        }
        .background(VColor.background)
        .navigationBarTitleDisplayMode(.inline)
        .vOpaqueNavigationBar()
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Statistik")
                    .vFont(VFont.footnote.limited(to: 20))
                    .foregroundStyle(VColor.textSecondary)
            }
        }
        .navigationDestination(item: $combined) { itemID in
            OtherOutfitsView(start: .item(itemID)) {
                combined = nil
                onShowToday()
            }
        }
    }

    // MARK: - Statistics

    @ViewBuilder
    private func statistics(_ stats: WardrobeStats, items: [EngineItem]) -> some View {
        share(stats)
        VAdaptiveStack(spacing: VSpacing.sm) {
            StatCard(value: "\(stats.entries)", label: "Trageeinträge")
            StatCard(
                value: "\(stats.rediscovered)",
                label: stats.rediscovered == 1 ? "Teil wiederentdeckt" : "Teile wiederentdeckt",
                surface: VColor.brandSubtle
            )
        }
        WeeklyChart(weeks: stats.weeks)
        if let most = stats.mostWorn, let item = item(most.id) { mostWorn(item, count: most.count) }
        average(stats)
        let request = OutfitRequest.today(weather: weather, colorProfile: colorProfile, calendar: calendar, wearLogs: wearLogs)
        if let rare = stats.rediscovery(in: items, request: request), let item = item(rare.id) {
            rarelyWorn(item, count: rare.count, wasWornBefore: stats.wasWornBefore(rare.id))
        }
        Text("Mehr aus Vorhandenem machen – ganz ohne Vergleich.")
            .vFont(VFont.footnote)
            .foregroundStyle(VColor.textSecondary)
    }

    private func share(_ stats: WardrobeStats) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.m) {
            VAdaptiveStack(spacing: VSpacing.m) {
                Text("\(stats.sharePercent)\u{A0}%")
                    .vFont(VFont.bigNumber)
                    .fixedSize()
                Text("deiner Garderobe getragen\n\(stats.wornCount) von \(stats.activeCount) Teilen")
                    .vFont(VFont.callout)
            }
            .foregroundStyle(VColor.textPrimary)
            ProgressBar(
                value: Double(stats.sharePercent) / 100, fill: VColor.actionPrimaryPressed, track: VColor.card, height: 8
            )
        }
        .padding(VSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func mostWorn(_ item: ClothingItem, count: Int) -> some View {
        VAdaptiveStack(spacing: VSpacing.sm) {
            picture(item, size: 64, cornerRadius: VRadius.input)
            VStack(alignment: .leading, spacing: VSpacing.xs) {
                Text("Dein meistgetragenes Teil")
                    .vFont(VFont.bodyEmphasized)
                    .foregroundStyle(VColor.textPrimary)
                Text("\(item.name) · \(count)× getragen")
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private func average(_ stats: WardrobeStats) -> some View {
        VCard {
            VStack(alignment: .leading, spacing: VSpacing.s) {
                Text("Durchschnittlich getragen pro Teil")
                    // "Durchschnittlich" fills the line at this size. Any larger and iOS breaks it without a hyphen.
                    .vFont(VFont.bodyEmphasized.limited(to: 40))
                Text(stats.averageWears.formatted(.number.precision(.fractionLength(0...1)).locale(Locale(identifier: "de_DE"))) + "×")
                    .vFont(VFont.sheetTitle)
                Text("So oft hast du die getragenen Teile im Schnitt angezogen.")
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
            }
            .foregroundStyle(VColor.textPrimary)
        }
        .accessibilityElement(children: .combine)
    }

    /// The name alone, because "Dein" doesn't fit every name ("Dein Weiße Sneaker").
    private func rarelyWorn(_ item: ClothingItem, count: Int, wasWornBefore: Bool) -> some View {
        VCard {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                VAdaptiveStack(spacing: VSpacing.m) {
                    picture(item, size: 88, cornerRadius: VRadius.image)
                    VStack(alignment: .leading, spacing: VSpacing.xs) {
                        Text(item.name)
                            .vFont(VFont.bodyEmphasized)
                            .foregroundStyle(VColor.textPrimary)
                        Text((wasWornBefore ? "\(count)× getragen" : "Noch ohne Eintrag") + " · Lust auf ein Wiedersehen?")
                            .vFont(VFont.footnote)
                            .foregroundStyle(VColor.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .combine)
                VButton("Neu kombinieren", kind: .secondary) { combined = item.id }
                    .accessibilityHint("Zeigt Outfits mit diesem Teil.")
            }
        }
    }

    private func picture(_ item: ClothingItem, size: CGFloat, cornerRadius: CGFloat) -> some View {
        ItemPicture(item: item, symbolSize: size * 0.36, cornerRadius: cornerRadius)
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            // The name is next to it.
            .accessibilityHidden(true)
    }

    // MARK: - Empty

    @ViewBuilder
    private func empty(_ stats: WardrobeStats) -> some View {
        Image(systemName: "chart.bar")
            .font(.system(size: 26))
            .foregroundStyle(VColor.actionPrimary)
            .frame(width: 64, height: 64)
            .background(VColor.brandSubtle, in: Circle())
            .accessibilityHidden(true)
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            Text("Noch keine Statistik.")
                .vFont(VFont.cardTitle)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text("Markiere Outfits als getragen. Nach den ersten Einträgen siehst du hier, was du oft und was du selten trägst.")
                .vFont(VFont.body)
                .foregroundStyle(VColor.textSecondary)
        }
        VCard {
            VStack(alignment: .leading, spacing: VSpacing.s) {
                Text("\(stats.entries) von \(WardrobeStats.minimumEntries) Einträgen bis zur ersten Auswertung")
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
                ProgressBar(value: Double(stats.entries) / Double(WardrobeStats.minimumEntries), height: 8)
            }
        }
        VButton("Zum heutigen Outfit", action: onShowToday)
        Text("Ganz ohne Vergleich mit anderen.")
            .vFont(VFont.footnote)
            .foregroundStyle(VColor.textSecondary)
    }

    // MARK: - Helpers

    private func item(_ id: UUID) -> ClothingItem? { wardrobe.first { $0.id == id } }

    /// "15. Nov. – 14. Dez."
    private static func periodLabel(_ stats: WardrobeStats) -> String {
        let format = Date.FormatStyle(locale: Locale(identifier: "de_DE")).day().month(.abbreviated)
        return "\(stats.firstDay.formatted(format)) – \(stats.lastDay.formatted(format))"
    }
}

private struct StatistikPreview: View {
    var container = PreviewData.container(wornThisMonth: true)

    var body: some View {
        NavigationStack { StatistikView {} }
            .modelContainer(container)
            .environment(WeatherModel.preview(.loading))
            .environment(CalendarModel.preview())
            .environment(ColorProfileModel.preview(.winter))
            .environment(TodayModel.preview())
    }
}

#Preview("Light") { StatistikPreview() }
#Preview("Dark") { StatistikPreview().preferredColorScheme(.dark) }
#Preview("Light · leer") { StatistikPreview(container: PreviewData.container(wornToday: true)) }
#Preview("Dark · leer") { StatistikPreview(container: PreviewData.container()).preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { StatistikPreview().dynamicTypeSize(.accessibility5) }
