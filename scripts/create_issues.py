#!/usr/bin/env python3
"""
Vestire – Anforderungen als GitHub-Issues anlegen.

Voraussetzung:  brew install gh   &&   gh auth login
Quelle der Wahrheit für docs/anforderungen.md (wird mit --preview erzeugt).
Aufruf:
  python3 create_issues.py --preview            # nur Markdown-Vorschau ausgeben
  python3 create_issues.py --repo USER/vestire  # Labels + Issues anlegen

Jede Anforderung = ein Issue: User Story, Akzeptanzkriterien, Priorität (Muss/Soll/Kann)
und Modul-Label. Das Skript überspringt Issues, deren Titel im Repo schon existiert.
"""
import argparse, json, subprocess, sys
from urllib.parse import quote

LABELS = {
    "Muss": ("B60205", "Priorität: muss in v1 enthalten sein"),
    "Soll": ("FBCA04", "Priorität: soll in v1 enthalten sein"),
    "Kann": ("0E8A16", "Priorität: kann, falls Zeit bleibt"),
    "Einstieg & Farbanalyse": ("2F4F86", "Modul"),
    "Heute": ("2F4F86", "Modul"),
    "Kleiderschrank": ("2F4F86", "Modul"),
    "Entdecken & Statistik": ("2F4F86", "Modul"),
    "Profil & Datenschutz": ("2F4F86", "Modul"),
    "Querschnitt": ("5E6168", "Nicht-funktionale Anforderung"),
    "Fehler": ("D93F0B", "Fehlermeldung / Bug"),
}

# (ID, Priorität, Modul, Titel, Rolle/Ziel/Nutzen, [Akzeptanzkriterien], Figma-Screens)
REQ = [
 ("A-01","Muss","Einstieg & Farbanalyse","Onboarding mit Einwilligung",
  "Als neue Nutzerin möchte ich beim ersten Start verstehen, was Vestire macht und welche Daten genutzt werden, damit ich bewusst zustimmen kann.",
  ["Ablauf Willkommen → Dein Alltag → Deine Farben (6 Schritte, Fortschritt sichtbar)",
   "Wetter und Kalender sind optional und lassen sich überspringen",
   "Vor dem ersten Selfie wird eine ausdrückliche Einwilligung eingeholt; ohne Zustimmung kein Kamerazugriff",
   "Jeder Schritt hat einen Weg zurück oder zum Überspringen – keine Sackgasse"],
  "Flow-01, 02, 03"),
 ("A-02","Muss","Einstieg & Farbanalyse","Farbanalyse per Selfie auf dem Gerät",
  "Als Nutzerin möchte ich per Selfie meinen Farbtyp ermitteln, damit Outfits zu mir passen.",
  ["Die Analyse läuft vollständig auf dem iPhone, kein Upload",
   "Ergebnis ist genau einer von 4 Farbtypen (Frühling, Sommer, Herbst, Winter) mit Unterton",
   "Ergebnis ist als KI-generiert und illustrativ gekennzeichnet (EU AI Act Art. 50)",
   "Es werden keine Rückschlüsse auf Ethnie oder andere sensible Merkmale gezogen (Art. 5)",
   "Das Selfie wird nach der Analyse nicht dauerhaft gespeichert und ist vom iCloud-Backup ausgeschlossen"],
  "Flow-04, 05"),
 ("A-03","Muss","Einstieg & Farbanalyse","Fragebogen statt Selfie",
  "Als Nutzerin ohne Selfie möchte ich meinen Farbtyp über wenige Fragen bestimmen, damit ich die App trotzdem voll nutzen kann.",
  ["3 Fragen mit Einfachauswahl, Fortschritt 1/3 bis 3/3",
   "Ergebnis nutzt dieselben 4 Farbtypen wie die Selfie-Analyse",
   "Erreichbar von „Deine Farben“, „Kamera nicht erlaubt“ und „Analyse unterbrochen“",
   "Hinweis: Einschätzung ist illustrativ"],
  "Flow-03a"),
 ("A-04","Muss","Einstieg & Farbanalyse","Kamera nicht erlaubt abfangen",
  "Als Nutzerin, die den Kamerazugriff abgelehnt hat, möchte ich verstehen, wie es weitergeht, damit ich nicht festhänge.",
  ["Bei verweigertem Zugriff erscheint ein eigener Screen statt einer leeren Kamera",
   "Button öffnet die iOS-Einstellungen der App",
   "Alternative „Fragebogen statt Selfie“ ist direkt erreichbar"],
  "Flow-04a"),
 ("A-05","Soll","Einstieg & Farbanalyse","Unterbrochene Analyse",
  "Als Nutzerin, deren Analyse abgebrochen wurde, möchte ich neu starten oder ausweichen können, damit kein halbes Ergebnis entsteht.",
  ["Wird die App während der Analyse geschlossen, startet sie beim nächsten Öffnen mit dem Screen „Analyse unterbrochen“",
   "Es wird nichts gespeichert; das Selfie wird verworfen",
   "Optionen: „Analyse neu starten“ oder „Fragebogen nutzen“"],
  "Flow-05a"),
 ("A-06","Muss","Einstieg & Farbanalyse","Farbprofil anzeigen",
  "Als Nutzerin möchte ich mein Farbprofil mit Beispielfarben sehen, damit ich die Empfehlungen nachvollziehen kann.",
  ["Zeigt Farbtyp (z. B. „Warmer Frühling“), 5 Alltagsfarben und eine kurze Erklärung",
   "Hinweis „illustrativ, nicht wissenschaftlich validiert“ ist sichtbar",
   "Jederzeit über Profil → Farbprofil erreichbar"],
  "Flow-06"),
 ("A-07","Soll","Einstieg & Farbanalyse","Farbprofil bestätigen („Passt das zu dir?“)",
  "Als Nutzerin möchte ich das Ergebnis korrigieren können, damit Vorschläge zu meinem Gefühl passen.",
  ["Auswahl: passt / eher kühler / eher kräftiger / unsicher",
   "Die Antwort wird gespeichert und fließt in die Outfitregeln ein",
   "„Analyse wiederholen“ ist möglich"],
  "Flow-06a"),
 ("H-01","Muss","Heute","Tagesoutfit vorschlagen (regelbasiert)",
  "Als Nutzerin möchte ich morgens ein Outfit aus meinem eigenen Schrank sehen, damit ich weniger grübeln muss.",
  ["Zeigt genau ein Outfit aus vorhandenen, nicht archivierten Teilen",
   "Regeln berücksichtigen Temperatur/Regen, Termine (falls verbunden) und Farbtyp",
   "Ein Begründungssatz erklärt die Auswahl (z. B. „Für 17° und dein Meeting …“)",
   "Ab 3 Teilen im Schrank; darunter Hinweis mit Link zum Hinzufügen",
   "Kein LLM in v1 – Regeln/Templates, deterministisch testbar"],
  "Flow-07"),
 ("H-02","Muss","Heute","Andere Outfits",
  "Als Nutzerin möchte ich Alternativen sehen, wenn mir der Vorschlag nicht gefällt.",
  ["Mindestens 2 alternative Outfits mit kurzer Begründung",
   "„Dieses Outfit wählen“ ersetzt den Vorschlag auf Heute",
   "Erreichbar über „Anderes Outfit“ auf Heute und Outfitdetail"],
  "Flow-08"),
 ("H-03","Muss","Heute","Outfit als getragen markieren mit Rückgängig",
  "Als Nutzerin möchte ich festhalten, was ich trage, damit Statistik und Vorschläge besser werden.",
  ["„Anziehen“/„Angezogen“ erhöht die Trageanzahl jedes Teils um 1 und speichert das Datum",
   "Bestätigungsscreen „Gut angezogen.“",
   "„Eintrag rückgängig machen“ stellt alle Zähler exakt wieder her",
   "Pro Tag höchstens ein Eintrag je Outfit"],
  "Flow-09"),
 ("H-04","Muss","Heute","Heute ohne Farbprofil",
  "Als Nutzerin ohne Farbprofil möchte ich trotzdem einen Vorschlag bekommen, damit die App sofort nützlich ist.",
  ["Hinweiskarte „Noch kein Farbprofil“ oben auf Heute",
   "Vorschlag basiert nur auf Wetter und Terminen; die Begründung erwähnt keine Palette",
   "Link „Farbprofil erstellen“ führt in die Analyse"],
  "Flow-07a"),
 ("H-05","Soll","Heute","Outfitdetail mit Erklärung",
  "Als Nutzerin möchte ich sehen, aus welchen Teilen ein Outfit besteht und warum die Farben harmonieren.",
  ["Liste aller Teile mit Bild",
   "Erklärung der Farbharmonie bezogen auf den Farbtyp",
   "Aktionen „Anderes Outfit“ und „Angezogen“"],
  "Flow-17"),
 ("K-01","Muss","Kleiderschrank","Teil per Foto hinzufügen mit Freistellung",
  "Als Nutzerin möchte ich ein Kleidungsstück fotografieren und automatisch freistellen lassen, damit mein Schrank aufgeräumt aussieht.",
  ["Kamera oder Mediathek als Quelle",
   "Freistellung mit Vision (VNGenerateForegroundInstanceMaskRequest) auf dem Gerät",
   "Vergleich Original / Freigestellt; „Erneut fotografieren“ möglich"],
  "Flow-12, 13"),
 ("K-02","Muss","Kleiderschrank","Freistellen fehlgeschlagen",
  "Als Nutzerin möchte ich bei einer misslungenen Freistellung wissen, was ich tun kann.",
  ["Eigener Screen mit Original und 3 Tipps (Licht, Hintergrund, Lage)",
   "„Erneut fotografieren“ und „Ohne Freistellen speichern“"],
  "Flow-13a"),
 ("K-03","Muss","Kleiderschrank","Angaben vorschlagen und bearbeiten",
  "Als Nutzerin möchte ich, dass Kategorie, Farbe und Saison vorgeschlagen werden, damit das Erfassen schnell geht.",
  ["Kategorie, Hauptfarbe und Saison sind vorausgefüllt und änderbar",
   "Name ist Pflicht; Marke und Größe optional",
   "Kein Preisfeld (keine Preise in v1)"],
  "Flow-14"),
 ("K-04","Soll","Kleiderschrank","Gespeichert mit Rückgängig",
  "Als Nutzerin möchte ich ein versehentlich gespeichertes Teil sofort zurücknehmen können.",
  ["Bestätigung „Ein Liebling mehr.“ mit Rückgängig-Aktion",
   "„Noch ein Teil hinzufügen“ und „Zum Kleiderschrank“"],
  "Flow-15"),
 ("K-05","Muss","Kleiderschrank","Kleiderschrank durchsuchen und filtern",
  "Als Nutzerin möchte ich Teile schnell finden.",
  ["Suchfeld, Kategorie-Chips, Filter Farbe und Saison",
   "Trefferzahl wird angezeigt",
   "Bei 0 Treffern: Screen „Keine Teile gefunden“ mit „Filter zurücksetzen“"],
  "Flow-10, 10b"),
 ("K-06","Muss","Kleiderschrank","Leerer Kleiderschrank",
  "Als neue Nutzerin möchte ich wissen, wie ich anfange, wenn mein Schrank noch leer ist.",
  ["Leerzustand mit Erklärung und Button „Erstes Teil hinzufügen“",
   "Hinweis, dass Vorschläge ab 3 Teilen erscheinen"],
  "Flow-10a"),
 ("K-07","Muss","Kleiderschrank","Kleidungsdetail",
  "Als Nutzerin möchte ich zu jedem Teil sehen, wie oft und womit ich es trage.",
  ["Trageanzahl, Anzahl passender Outfits, passende Farben, letzte Tragedaten",
   "Keine Preise oder Kosten pro Tragen",
   "„Als getragen markieren“"],
  "Flow-16"),
 ("K-08","Muss","Kleiderschrank","Teil bearbeiten",
  "Als Nutzerin möchte ich Angaben zu einem Teil nachträglich ändern.",
  ["„Bearbeiten“ im Kleidungsdetail öffnet die Angaben mit aktuellen Werten",
   "Änderungen sind sofort in Schrank und Vorschlägen sichtbar"],
  "Flow-16"),
 ("K-09","Muss","Kleiderschrank","Teil archivieren und wiederherstellen",
  "Als Nutzerin möchte ich Teile, die ich gerade nicht trage, ausblenden, ohne ihren Verlauf zu verlieren.",
  ["„Teil archivieren“ fragt per Dialog nach Bestätigung",
   "Archivierte Teile erscheinen nicht in Schrank und Vorschlägen; Trageverlauf bleibt",
   "Archiv unter Kleiderschrank → Archiv mit „Wiederherstellen“ je Teil"],
  "Flow-16, 16a, 16b"),
 ("E-01","Soll","Entdecken & Statistik","Entdecken: Kombinationen aus dem eigenen Schrank",
  "Als Nutzerin möchte ich neue Kombinationen aus vorhandenen Teilen entdecken.",
  ["Zeigt Farbtyp-Karte und Kombinationen nur aus eigenen Teilen",
   "Farbkombination mit Erklärung und „Diese Kombination anziehen“",
   "Keine Kauf- oder Shoppingvorschläge"],
  "Flow-18, 19"),
 ("E-02","Soll","Entdecken & Statistik","Statistik der letzten 30 Tage",
  "Als Nutzerin möchte ich sehen, wie viel von meinem Schrank ich wirklich trage.",
  ["Anteil getragener Teile, Trageeinträge, Verlauf je Woche, meist- und selten getragene Teile",
   "Keine Preise, kein Vergleich mit anderen Personen"],
  "Flow-20"),
 ("E-03","Soll","Entdecken & Statistik","Leere Statistik",
  "Als neue Nutzerin möchte ich verstehen, warum die Statistik noch leer ist.",
  ["Leerzustand mit Fortschritt „0 von 3 Einträgen“",
   "Button „Zum heutigen Outfit“"],
  "Flow-20a"),
 ("P-01","Muss","Profil & Datenschutz","Daten löschen",
  "Als Nutzerin möchte ich meine Daten vollständig löschen können, damit ich die Kontrolle behalte (DSGVO).",
  ["„Selfies und Farbprofil löschen“ und „Alle App-Daten löschen“",
   "Beide Aktionen mit Bestätigungsdialog",
   "Aufbewahrungsfrist ist auf dem Datenschutz-Screen genannt",
   "Nach dem Löschen enthält die App keine Reste (auch nicht im App-Container)"],
  "Flow-22"),
 ("P-02","Muss","Profil & Datenschutz","Ehrliche Datenschutz-Übersicht",
  "Als Nutzerin möchte ich, dass jede Datenschutzaussage in der App stimmt.",
  ["„Deine Selfies bleiben auf deinem iPhone“ stimmt technisch (Backup-Ausschluss)",
   "Status von Kalender und Standort ist auf Profil, Datenschutz und Heute identisch",
   "Keine Daten an Dritte außer der Wetterabfrage (nur Stadt)"],
  "Flow-21, 22"),
 ("P-03","Soll","Profil & Datenschutz","Wetter einbinden",
  "Als Nutzerin möchte ich, dass das Wetter in den Vorschlag einfließt.",
  ["Daten von Bright Sky (DWD), Standort manuell oder ungefähr",
   "Offline/Fehler: letzter bekannter Stand mit Hinweis, Vorschlag funktioniert weiter",
   "Wetter ist abschaltbar"],
  "Flow-07, 22"),
 ("P-04","Soll","Profil & Datenschutz","Kalender optional verbinden",
  "Als Nutzerin möchte ich Termine berücksichtigen lassen, ohne dass Vestire etwas verändert.",
  ["Nur Lesezugriff über EventKit; Auswahl einzelner Kalender",
   "Verweigerter Zugriff führt zu „Kein Kalenderzugriff“ mit Weg zu den Einstellungen",
   "Ohne Kalender funktioniert Heute weiterhin"],
  "Flow-24, 24a"),
 ("P-05","Soll","Profil & Datenschutz","Erscheinungsbild und Lesbarkeit",
  "Als Nutzerin möchte ich Hell/Dunkel wählen und die Systemtextgröße nutzen.",
  ["System / Hell / Dunkel umschaltbar",
   "Dynamic Type, erhöhter Kontrast und reduzierte Bewegung werden unterstützt"],
  "Flow-23"),
 ("P-06","Kann","Profil & Datenschutz","Outfit teilen",
  "Als Nutzerin möchte ich ein Outfit als Bild teilen.",
  ["Share-Sheet mit Outfitbild und App-Namen",
   "Geteilt wird nur das Bild – kein Selfie, kein Farbprofil, kein Standort"],
  "Flow-09a"),
 ("P-07","Kann","Heute","Widget mit Tagesoutfit",
  "Als Nutzerin möchte ich mein Tagesoutfit auf dem Homescreen sehen.",
  ["Kleines und mittleres Widget mit Outfitbild und Wetter",
   "Tippen öffnet Heute"], "–"),
 ("Q-01","Muss","Querschnitt","Barrierefreiheit",
  "Als Nutzerin mit Einschränkungen möchte ich die App vollständig bedienen können.",
  ["Textkontrast mindestens WCAG AA (4,5:1)",
   "Touch-Ziele mindestens 44 × 44 pt",
   "VoiceOver-Labels für alle Bedienelemente und Bilder"], "alle"),
 ("Q-02","Muss","Querschnitt","Lokale Datenhaltung",
  "Als Nutzerin möchte ich, dass meine Daten auf dem iPhone bleiben.",
  ["SwiftData lokal, kein eigenes Backend, kein Login in v1",
   "Daten bleiben nach Neustart und Update erhalten"], "–"),
 ("Q-03","Soll","Querschnitt","Automatisierte Tests für Outfitlogik",
  "Als Team wollen wir die Outfitregeln automatisch prüfen, damit Änderungen nichts kaputt machen.",
  ["XCTest-Fälle für Regen, Kälte, Termin, ohne Farbprofil, < 3 Teile, nur archivierte Teile",
   "UI-Test für den Hauptpfad Onboarding → Heute → Angezogen"], "–"),
]

def body(r):
    rid, prio, mod, title, story, ac, screens = r
    lines = [f"**User Story**\n\n{story}\n", "**Akzeptanzkriterien**\n"]
    lines += [f"- [ ] {a}" for a in ac]
    lines += ["", f"**Priorität:** {prio}  \n**Modul:** {mod}  \n**Figma:** {screens}  \n**Anforderungs-ID:** {rid}"]
    return "\n".join(lines)

def preview():
    out = ["# Vestire – Anforderungen (Issues)\n"]
    for p in ("Muss", "Soll", "Kann"):
        items = [r for r in REQ if r[1] == p]
        out.append(f"\n## {p} ({len(items)})\n")
        for r in items:
            out.append(f"### [{r[0]}] {r[3]}\n\n{body(r)}\n")
    return "\n".join(out)

def gh_api(path, method="GET", payload=None):
    """REST-Aufruf über die GitHub CLI (funktioniert auch ohne GraphQL)."""
    cmd = ["gh", "api", path, "--method", method]
    if payload is not None:
        cmd += ["--input", "-"]
    p = subprocess.run(cmd, text=True, capture_output=True,
                       input=json.dumps(payload) if payload is not None else None)
    return p.returncode, (json.loads(p.stdout) if p.stdout.strip() else None), p.stderr

def create(repo):
    for name, (color, desc) in LABELS.items():
        rc, _, _ = gh_api(f"repos/{repo}/labels", "POST", {"name": name, "color": color, "description": desc})
        if rc != 0:  # existiert schon -> aktualisieren
            gh_api(f"repos/{repo}/labels/{quote(name)}", "PATCH", {"color": color, "description": desc})
    have, page = set(), 1
    while True:
        rc, items, err = gh_api(f"repos/{repo}/issues?state=all&per_page=100&page={page}")
        if rc != 0: sys.exit("Fehler beim Lesen der Issues: " + err)
        have |= {i["title"] for i in items}
        if len(items) < 100: break
        page += 1
    for r in REQ:
        title = f"[{r[0]}] {r[3]}"
        if title in have:
            print("übersprungen:", title); continue
        rc, res, err = gh_api(f"repos/{repo}/issues", "POST", {"title": title, "body": body(r), "labels": [r[1], r[2]]})
        if rc != 0: sys.exit(f"Fehler bei {title}: {err}")
        print(f"angelegt: #{res['number']} {title}")

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo"); ap.add_argument("--preview", action="store_true")
    a = ap.parse_args()
    if a.preview or not a.repo:
        print(preview())
    else:
        create(a.repo)
