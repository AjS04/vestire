import Charts
import SwiftUI
import DesignSystem
import VestireCore

/// "Getragen im Verlauf" (Flow-20): one bar per week with its number. At accessibility text sizes each
/// week is a row, because four labels don't fit side by side.
struct WeeklyChart: View {
    let weeks: [WardrobeStats.Week]
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VCard {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                VAdaptiveStack(alignment: .firstTextBaseline) {
                    Text("Getragen im Verlauf")
                        .vFont(VFont.bodyEmphasized)
                        .foregroundStyle(VColor.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("Einträge pro Woche")
                        .vFont(VFont.caption)
                        .foregroundStyle(VColor.textSecondary)
                }
                if dynamicTypeSize.isAccessibilitySize { rows } else { chart }
                Text("Woche 4 sind die letzten 7 Tage.")
                    .vFont(VFont.caption)
                    .foregroundStyle(VColor.textSecondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Getragen im Verlauf")
        .accessibilityValue(Self.summary(weeks))
    }

    /// "Woche 1: 12 Einträge, Woche 2: 1 Eintrag, … Woche 4, die letzten 7 Tage: 17 Einträge"
    static func summary(_ weeks: [WardrobeStats.Week]) -> String {
        weeks.map { week in
            "Woche \(week.number)\(week.isCurrent ? ", die letzten 7 Tage" : ""): \(week.entries) \(week.entries == 1 ? "Eintrag" : "Einträge")"
        }
        .joined(separator: ", ")
    }

    private func color(_ week: WardrobeStats.Week) -> Color {
        week.isCurrent ? VColor.actionPrimaryPressed : VColor.accentLine
    }

    private var chart: some View {
        Chart(weeks) { week in
            BarMark(x: .value("Woche", "Woche \(week.number)"), y: .value("Einträge", week.entries), width: .ratio(0.72))
                .foregroundStyle(color(week))
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: VSpacing.s, topTrailingRadius: VSpacing.s))
                .annotation(position: .top, spacing: VSpacing.xs) {
                    Text("\(week.entries)")
                        .vFont(VFont.caption)
                        .foregroundStyle(VColor.textPrimary)
                }
        }
        // All weeks empty would otherwise stretch the axis around 0.
        .chartYScale(domain: 0...max(1, weeks.map(\.entries).max() ?? 1))
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel {
                    if let label = value.as(String.self) {
                        Text(label)
                            .vFont(VFont.swatchLabel)
                            .foregroundStyle(VColor.textPrimary)
                    }
                }
            }
        }
        .frame(height: 136)
        .padding(.top, VSpacing.m)
    }

    private var rows: some View {
        let highest = Double(max(1, weeks.map(\.entries).max() ?? 1))
        return VStack(alignment: .leading, spacing: VSpacing.sm) {
            ForEach(weeks) { week in
                VStack(alignment: .leading, spacing: VSpacing.xs) {
                    HStack {
                        Text("Woche \(week.number)")
                        Spacer()
                        Text("\(week.entries)")
                    }
                    .vFont(VFont.caption)
                    .foregroundStyle(VColor.textPrimary)
                    ProgressBar(value: Double(week.entries) / highest, fill: color(week), height: 12)
                }
            }
        }
    }
}

private struct WeeklyChartPreview: View {
    var body: some View {
        let now = Date.now
        let records = [1, 2, 3, 5, 9, 10, 16, 17, 18, 25].map {
            WearRecord(date: now.addingTimeInterval(-Double($0) * 86_400), itemIDs: [])
        }
        ScrollView { WeeklyChart(weeks: WardrobeStats(records: records, activeItems: []).weeks).padding(VSpacing.page) }
            .background(VColor.background)
    }
}

#Preview("Light") { WeeklyChartPreview() }
#Preview("Dark") { WeeklyChartPreview().preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { WeeklyChartPreview().dynamicTypeSize(.accessibility5) }
