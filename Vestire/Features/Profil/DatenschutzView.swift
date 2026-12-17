import SwiftUI
import DesignSystem
import VestireServices

/// Flow-22 · Datenschutz (P-01, P-02). Every sentence here must be true in the code:
/// `PrivacyAuditTests` and `DataEraserTests` check what can be checked automatically.
struct DatenschutzView: View {
    private enum Outcome { case deleted, failed }

    @Environment(WeatherModel.self) private var weather
    @Environment(CalendarModel.self) private var calendar
    @Environment(\.erase) private var erase
    @State private var showsWeather = false
    @State private var showsCalendar = false
    @State private var confirmsColorProfile = false
    @State private var confirmsAll = false
    @State private var outcome: Outcome?
    @State private var position = ScrollPosition()

    var body: some View {
        let permissions = PermissionStatus(weather.permissions, calendar: calendar.permission)

        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.l) {
                Text("Deine Daten bleiben deine.")
                    .vFont(VFont.screenTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                promise
                block("Kein Selfie-Upload.") {
                    paragraph(PrivacyCopy.selfie, VFont.body)
                }
                block("Du entscheidest, was du teilst.") {
                    VListGroup {
                        VListRow("Kalenderzugriff", value: permissions.calendar.label, systemImage: "calendar", hasError: permissions.calendar == .denied) {
                            showsCalendar = true
                        }
                        VListRow("Wetterstandort", value: permissions.location.detailLabel, systemImage: "mappin.and.ellipse", hasError: permissions.location == .denied) {
                            showsWeather = true
                        }
                    }
                    paragraph(PrivacyCopy.weather, VFont.footnote)
                }
                block("Löschen heißt löschen.") {
                    paragraph(PrivacyCopy.retention, VFont.footnote)
                    paragraph(PrivacyCopy.deletion, VFont.subheadline)
                    VButton("Selfies und Farbprofil löschen", kind: .secondary) { confirmsColorProfile = true }
                    VButton("Alle App-Daten löschen", kind: .tertiary) { confirmsAll = true }
                    // In the page, so it never covers the buttons.
                    outcomeMessage
                }
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.m)
            .padding(.bottom, VSpacing.xl)
        }
        .background(VColor.background)
        .navigationTitle("Datenschutz")
        .navigationBarTitleDisplayMode(.inline)
        // Room for the text; the way back is in the navigation bar.
        .toolbar(.hidden, for: .tabBar)
        .navigationDestination(isPresented: $showsWeather) { WeatherSettingsView() }
        .navigationDestination(isPresented: $showsCalendar) { KalenderView { showsCalendar = false } }
        .scrollPosition($position)
        .vDialog(isPresented: $confirmsColorProfile) {
            VDialog(
                title: "Selfies und Farbprofil löschen?",
                message: "Dein Farbprofil, deine Einwilligung und eine unterbrochene Farbanalyse werden gelöscht. Deine Kleidung bleibt erhalten.",
                note: "Selfies speichert Vestire nie. Es sind also keine mehr da.",
                confirmLabel: "Löschen",
                onConfirm: {
                    confirmsColorProfile = false
                    show(erase.colorProfile() ? .deleted : .failed)
                },
                onCancel: { confirmsColorProfile = false }
            )
        }
        .vDialog(isPresented: $confirmsAll) {
            VDialog(
                title: "Alle App-Daten löschen?",
                message: "Kleidung, Fotos, Trageverlauf, Farbprofil und Einstellungen werden von diesem iPhone gelöscht. Danach beginnt Vestire wieder von vorn.",
                note: "Das lässt sich nicht rückgängig machen.",
                confirmLabel: "Alles löschen",
                onConfirm: {
                    confirmsAll = false
                    erase.all()
                },
                onCancel: { confirmsAll = false }
            )
        }
    }

    // MARK: - Content

    private var promise: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            HStack(spacing: VSpacing.sm) {
                Image(systemName: "checkmark.shield")
                    .font(.system(size: 28))
                    .foregroundStyle(VColor.textPrimary)
                    .frame(width: 32, height: 32)
                    .accessibilityHidden(true)
                Text("Privat. Auf deinem iPhone.")
                    .vFont(VFont.cardTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
            }
            VPrivacyLine(PrivacyCopy.promise)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(VSpacing.m)
        .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
    }

    private func block(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            Text(title)
                .vFont(VFont.cardTitle)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func paragraph(_ text: String, _ style: VTextStyle) -> some View {
        Text(text)
            .vFont(style)
            .foregroundStyle(VColor.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Outcome

    @ViewBuilder
    private var outcomeMessage: some View {
        switch outcome {
        case .deleted: VToast("Farbprofil gelöscht")
        case .failed: VHintCard("Nicht alles konnte gelöscht werden. Versuche es noch einmal.", systemImage: "exclamationmark.triangle")
        case nil: EmptyView()
        }
    }

    private func show(_ new: Outcome) {
        withVAnimation { outcome = new } completion: {
            withVAnimation { position.scrollTo(edge: .bottom) }
        }
        AccessibilityNotification.Announcement(
            new == .deleted ? "Farbprofil gelöscht" : "Nicht alles konnte gelöscht werden."
        ).post()
    }
}

private struct DatenschutzPreview: View {
    var weather = WeatherModel.preview(.current(WeatherSnapshot(
        context: .init(temperatureC: 18, isRaining: false), observedAt: .now, stationName: "Görlitz"
    )))

    var calendar = CalendarModel.previewConnected()

    var body: some View {
        NavigationStack { DatenschutzView() }.environment(weather).environment(calendar)
    }
}

#Preview("Light") { DatenschutzPreview() }
#Preview("Dark · Standort abgelehnt") {
    DatenschutzPreview(weather: .preview(.loading, authorization: .denied)).preferredColorScheme(.dark)
}
#Preview("Light · große Schrift") { DatenschutzPreview().dynamicTypeSize(.accessibility5) }
