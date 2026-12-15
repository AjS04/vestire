import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// Flow-24 · Kalender (P-04): choose calendars and connect them; Flow-24a when iOS refuses access.
/// Reached from Profil → Kalender and Datenschutz → Kalenderzugriff. iOS asks for access only when
/// "Ausgewählte Kalender verbinden" is tapped, never before.
///
/// iOS lists the calendars only after access is granted, so the list appears after connecting; until
/// then the screen says so (deviation from Figma, which shows the list before).
struct KalenderView: View {
    /// Leaves the screen ("Ohne Kalender fortfahren", "Fertig").
    let onDone: () -> Void

    @Environment(CalendarModel.self) private var calendar
    @Environment(\.scenePhase) private var scenePhase
    @State private var isConnecting = false

    var body: some View {
        Group {
            if calendar.authorization == .denied {
                KalenderDeniedView(onContinue: continueWithout)
            } else {
                selection
            }
        }
        .navigationTitle("Kalender")
        .navigationBarTitleDisplayMode(.inline)
        // Room for the action bar; the way back is in the navigation bar.
        .toolbar(.hidden, for: .tabBar)
        .onAppear { calendar.refresh() }
        // Back from the iOS settings.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { calendar.refresh() }
        }
    }

    // MARK: - Flow-24

    private var isConnected: Bool {
        if case .connected = calendar.permission { true } else { false }
    }

    private var selection: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.l) {
                Text("Dein Tag im Blick.")
                    .vFont(VFont.screenTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                intro
                VStack(alignment: .leading, spacing: VSpacing.sm) {
                    Text("Deine Kalender auswählen")
                        .vFont(VFont.cardTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    calendarList
                }
                events
                Text(calendar.authorization == .allowed
                     ? "Den Zugriff kannst du jederzeit in den iOS-Einstellungen widerrufen."
                     : "Die iOS-Freigabe folgt erst beim Verbinden. Zugriff jederzeit in den Einstellungen widerrufbar.")
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.m)
            .padding(.bottom, VSpacing.xl)
        }
        .background(VColor.background)
        .vActionBar {
            if isConnected {
                VButton("Fertig", action: onDone)
                VButton("Kalender trennen", kind: .tertiary, action: continueWithout)
                    .accessibilityHint("Vestire liest dann keine Termine mehr.")
            } else {
                VButton(isConnecting ? "Wird verbunden …" : "Ausgewählte Kalender verbinden", action: connect)
                    .disabled(isConnecting)
                    .accessibilityHint(calendar.authorization == .allowed ? "" : "Fragt nach dem Zugriff auf deinen Kalender.")
                VButton("Ohne Kalender fortfahren", kind: .tertiary, action: continueWithout)
            }
        }
    }

    private var intro: some View {
        HStack(alignment: .top, spacing: VSpacing.sm) {
            Image(systemName: "calendar.badge.checkmark")
                .font(.system(size: 24))
                .foregroundStyle(VColor.textPrimary)
                .frame(width: 28, height: 28)
                .accessibilityHidden(true)
            Text(PrivacyCopy.calendarIntro)
                .vFont(VFont.callout)
                .foregroundStyle(VColor.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(VSpacing.m)
        .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
    }

    @ViewBuilder
    private var calendarList: some View {
        if calendar.calendars.isEmpty {
            Text(calendar.authorization == .allowed
                 ? "Auf diesem iPhone gibt es keinen Kalender."
                 : "Nach der iOS-Freigabe erscheinen hier deine Kalender. Du wählst dann aus, welche Vestire lesen darf.")
                .vFont(VFont.subheadline)
                .foregroundStyle(VColor.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(VSpacing.m)
                .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.group, style: .continuous))
        } else {
            VListGroup {
                ForEach(calendar.calendars) { info in
                    CalendarChoiceRow(
                        title: info.title, isSelected: calendar.settings.selectedIDs.contains(info.id)
                    ) { calendar.toggle(info) }
                }
            }
        }
    }

    @ViewBuilder
    private var events: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            let date = HeuteView.dateLabel(.now)
            let overline = isConnected ? "Heute · \(date)" : "Beispiel · \(date)"
            Text(overline.uppercased())
                .vFont(VFont.footnote.weight(.semibold))
                .foregroundStyle(VColor.textSecondary)
                .accessibilityLabel(overline)
            if !isConnected {
                AppointmentRow("09:30", "Team-Meeting", "Arbeit · Entspannt elegant")
                AppointmentRow("18:00", "Abendessen", "Privat · Entspannt ausgehen")
            } else if calendar.todayEvents.isEmpty {
                Text("Heute stehen in den ausgewählten Kalendern keine Termine.")
                    .vFont(VFont.subheadline)
                    .foregroundStyle(VColor.textSecondary)
            } else {
                ForEach(calendar.todayEvents, id: \.self) { AppointmentRow($0) }
            }
        }
    }

    // MARK: - Actions

    private func connect() {
        isConnecting = true
        Task {
            await calendar.connect()
            isConnecting = false
        }
    }

    private func continueWithout() {
        calendar.disconnect()
        onDone()
    }
}

/// A calendar with "Ausgewählt" ✓ / "Nicht ausgewählt" (Flow-24). The whole row toggles.
private struct CalendarChoiceRow: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: VSpacing.sm) {
                VAdaptiveStack(spacing: VSpacing.sm) {
                    Text(title)
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(isSelected ? "Ausgewählt" : "Nicht ausgewählt")
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textSecondary)
                }
                Image(systemName: isSelected ? "checkmark.circle" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? VColor.actionPrimary : VColor.textSecondary)
                    .frame(width: 24, height: 24)
            }
            .padding(.horizontal, VSpacing.m)
            .padding(.vertical, VSpacing.sm)
            .frame(minHeight: VSize.rowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(isSelected ? "Ausgewählt" : "Nicht ausgewählt")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityHint(isSelected ? "Vestire liest diesen Kalender nicht mehr." : "Vestire liest diesen Kalender.")
    }
}

/// Flow-24a · Kein Kalenderzugriff. The screen switches back to Flow-24 by itself when access is
/// allowed in the iOS settings (the model is read again when the app becomes active).
struct KalenderDeniedView: View {
    let onContinue: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                Image(systemName: "calendar")
                    .font(.system(size: 26))
                    .foregroundStyle(VColor.actionPrimary)
                    .frame(width: 64, height: 64)
                    .background(VColor.brandSubtle, in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: VSpacing.s) {
                    Text("Kein Kalenderzugriff.")
                        .vFont(VFont.screenTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text("Vestire funktioniert auch ohne Termine. Vorschläge richten sich dann nach Wetter und Farbprofil.")
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textSecondary)
                }
                VHintCard(PrivacyCopy.calendarPromise + " Den Zugriff kannst du jederzeit in den iOS-Einstellungen erlauben.")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.m)
            .padding(.bottom, VSpacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(VColor.background)
        .vActionBar {
            VButton("In Einstellungen erlauben", action: openSettings)
            VButton("Ohne Kalender weiter", kind: .secondary, action: onContinue)
        }
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        openURL(url)
    }
}

#Preview("Light · vor dem Verbinden") {
    NavigationStack { KalenderView {} }
        .environment(CalendarModel.preview(PreviewCalendarSource(authorization: .notDetermined)))
}
#Preview("Dark · verbunden") {
    NavigationStack { KalenderView {} }
        .environment(CalendarModel.previewConnected())
        .preferredColorScheme(.dark)
}
#Preview("Light · verbunden, große Schrift") {
    NavigationStack { KalenderView {} }
        .environment(CalendarModel.previewConnected())
        .dynamicTypeSize(.accessibility3)
}
#Preview("Light · kein Zugriff") {
    NavigationStack { KalenderView {} }
        .environment(CalendarModel.preview(PreviewCalendarSource(authorization: .denied)))
}
#Preview("Dark · kein Zugriff") {
    NavigationStack { KalenderView {} }
        .environment(CalendarModel.preview(PreviewCalendarSource(authorization: .denied)))
        .preferredColorScheme(.dark)
}
