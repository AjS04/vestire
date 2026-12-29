# Gerätetest T1–T11

Stand: 20.12.2026. Manueller Test auf einem echten iPhone. Er deckt ab, was der Simulator nicht kann: Kamera, Vision (Freistellen, Kategorie, Gesichtsanalyse), VoiceOver, echte Kalender und die Teilen-Ziele von iOS.

| | |
|---|---|
| Gerät | iPhone 13 |
| iOS | 27 (die App ist für iOS 26 gebaut und läuft auch unter iOS 27) |
| Stand der App | `v1.0.0-rc2` |
| Datum | 20.12.2026 |
| Durchgeführt von | Sandeep |
| Ergebnis | **11 von 11 bestanden** |

**Der Test gilt für rc2.** Für die späteren Versionen bis zum aktuellen Release Candidate `v1.0.0-rc6` wurde er nicht wiederholt; der Gerätetest der aktuellen Version ist noch offen (Stand 29.12.2026).

## Ergebnisse

| Nr. | Was geprüft wurde | Anforderung | Ergebnis |
|---|---|---|---|
| T1 | Wetter: aktueller Ort, Wetterkarte auf Heute | P-03 | bestanden |
| T2 | Kalender verbinden, einzelne Kalender abwählen; abgewählte Kalender erscheinen nicht | P-04 | bestanden |
| T3 | Kamera und Freistellen mit einem echten Kleidungsstück | K-01 | bestanden |
| T4 | Kategorie lernt aus Korrekturen | K-03 | bestanden |
| T5 | Foto entfernen in „Teil bearbeiten“ | K-08 | bestanden |
| T6 | Kamera nicht erlaubt | A-04 | bestanden |
| T7 | Farbanalyse per Selfie | A-02 | bestanden |
| T8 | Outfit teilen, auch „Bild sichern“ | P-06 | bestanden |
| T9 | VoiceOver: Teil hinzufügen | Q-01 | bestanden |
| T10 | Größte Schrift und Dunkelmodus | Q-01, P-05 | bestanden |
| T11 | Alle App-Daten löschen | P-01 | bestanden |

**Nicht geprüft:** Dateischutz bei gesperrtem iPhone (V2). Er ist in der Oberfläche nicht sichtbar und bleibt „im Code geprüft“ ([sicherheit-datenschutz.md](sicherheit-datenschutz.md)).

Die weiteren Punkte der Liste „Open device tests“ in `docs/status.md`, die T1–T11 nicht abdecken, bleiben offen. Beispiele: Update über eine ältere Version (Q-02), unruhiges Motiv (K-02), App über Mitternacht offen (H-02).

## Rückmeldungen

Im Test gab es kein Problem, das einen Ablauf verhindert. Dazu kamen diese Eindrücke:

| Rückmeldung | Weiter in |
|---|---|
| Das Aussehen und Gefühl der App könnte besser sein | #116 (Haptik, Übergänge, gedrückter Zustand, Bilder in Kacheln) |
| Die Outfit-Vorschläge überzeugen nicht ganz | #117 (Analyse der Vorschläge, ohne die Bewertung zu ändern) |
| Seitentitel wie „Profil“ und „Kleiderschrank“ stehen zusätzlich zentriert oben, das wirkt seltsam | #115 (Layout-Prüfung) |
| Einige Abschnitte sind nicht sauber ausgerichtet | #115 (Layout-Prüfung) |

Diese Rückmeldungen sind Eindrücke aus einem Gerätetest, kein Usability-Test mit Aufgabenskript. Die Usability-Befunde für G2 und V2 kommen weiter aus dem Lo-Fi-Test ([lofi-test.md](lofi-test.md)).
