import SwiftUI
import DesignSystem
import VestireCore

/// One appointment on `surface/card`, r16, padding 12: time 16 SB · title 16 SB + context 13 R ·
/// calendar icon 20 (Flow-02, Flow-24, Outfitdetail).
struct AppointmentRow: View {
    let time: String
    let title: String
    let context: String

    init(_ time: String, _ title: String, _ context: String) {
        self.time = time
        self.title = title
        self.context = context
    }

    /// A real event: its calendar is the context.
    init(_ event: DayEvent) {
        self.init(event.timeLabel(), event.title, event.calendarTitle)
    }

    var body: some View {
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

private struct AppointmentRowGallery: View {
    var body: some View {
        VStack(spacing: VSpacing.s) {
            AppointmentRow("09:30", "Team-Meeting", "Arbeit")
            AppointmentRow("Ganztägig", "Geburtstag Ana", "Geburtstage")
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { AppointmentRowGallery() }
#Preview("Dark") { AppointmentRowGallery().preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { AppointmentRowGallery().dynamicTypeSize(.accessibility3) }
