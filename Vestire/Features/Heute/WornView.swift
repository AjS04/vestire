import SwiftUI
import DesignSystem
import VestireCore

/// "Gut angezogen." (Flow-09, H-03) — full screen after "Anziehen", with undo.
/// Heute keeps the "Angezogen ✓" state for the rest of the day.
struct WornView: View {
    let title: String
    let items: [ClothingItem]
    var date: Date = .now
    let onDone: () -> Void
    let onUndo: () -> Void

    private static let locale = Locale(identifier: "de_DE")

    private var weekday: String { date.formatted(.dateTime.weekday(.wide).locale(Self.locale)) }
    private var dayLabel: String { date.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Self.locale)) }
    private var countLabel: String { items.count == 1 ? "1 Teil" : "\(items.count) Teile" }
    private var countPossessive: String { items.count == 1 ? "deines Teils" : "deiner \(items.count) Teile" }

    var body: some View {
        NavigationStack {
            content
                .navigationBarTitleDisplayMode(.inline)
                .vOpaqueNavigationBar()
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Zurück zu Heute", systemImage: "chevron.left", action: onDone)
                            .tint(VColor.textPrimary)
                    }
                    ToolbarItem(placement: .principal) {
                        Text("Angezogen")
                            .vFont(VFont.footnote.limited(to: 20))
                            .foregroundStyle(VColor.textSecondary)
                    }
                    ToolbarItem(placement: .topBarTrailing) { ShareOutfitButton(items: items) }
                }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                Image(systemName: "checkmark")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(VColor.textPrimary)
                    .frame(width: 40, height: 40)
                    .background(VColor.brandSubtle, in: Circle())
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: VSpacing.m) {
                    Text("Gut angezogen.")
                        .vFont(VFont.screenTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text("Ganz du. Dein Outfit ist für heute eingetragen. Hab einen schönen \(weekday).")
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textSecondary)
                }

                FlatLay(items: items, height: 184, cornerRadius: VRadius.card, surface: VColor.card)

                VCard {
                    VStack(alignment: .leading, spacing: VSpacing.s) {
                        Text(title)
                            .vFont(VFont.bodyEmphasized)
                            .foregroundStyle(VColor.textPrimary)
                        Text("\(dayLabel) · \(countLabel) getragen")
                            .vFont(VFont.subheadline)
                            .foregroundStyle(VColor.textSecondary)
                        HStack(spacing: VSpacing.s) {
                            Image(systemName: "clock.arrow.circlepath")
                                .font(.system(size: 16))
                                .foregroundStyle(VColor.textPrimary)
                                .accessibilityHidden(true)
                            Text("Trageverlauf \(countPossessive) aktualisiert.")
                                .vFont(VFont.footnote)
                                .foregroundStyle(VColor.textPrimary)
                        }
                    }
                }
                .accessibilityElement(children: .combine)
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.m)
            .padding(.bottom, VSpacing.xl)
        }
        .background(VColor.background)
        .vActionBar {
            VButton("Zurück zu Heute", action: onDone)
            VButton("Eintrag rückgängig machen", kind: .tertiary, action: onUndo)
                .accessibilityHint("Entfernt den heutigen Eintrag. Die Tragezähler werden zurückgesetzt.")
        }
        .onAppear {
            AccessibilityNotification.Announcement("Gut angezogen.").post()
        }
    }
}

#Preview("Light") {
    WornView(title: "Bereit für den Regen", items: ClothingItem.makeSamples().prefix(4).map { $0 }, onDone: {}, onUndo: {})
}

#Preview("Dark") {
    WornView(title: "Bereit für den Regen", items: ClothingItem.makeSamples().prefix(4).map { $0 }, onDone: {}, onUndo: {})
        .preferredColorScheme(.dark)
}
