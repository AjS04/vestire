#!/usr/bin/env python3
"""Writes docs/beleg/testmatrix.md (Beleg V2) from the actual test names.

Usage (from the repo root):  python3 scripts/testmatrix.py

Requirement IDs come from docs/anforderungen.md. A test counts for a requirement when its
name or suite names the ID, or when the tables below assign it. Tests that end up with no
requirement are listed at the end, so a new test is never silently left out.
"""
import collections
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(ROOT, "docs", "beleg", "testmatrix.md")
ID = re.compile(r"\b([AHKPQE]-0\d)\b")

# Unit tests: file name, or "file · suite" when a file covers several requirements.
UNIT = {
    "ColorIdeaTests": ["E-01"],
    "ColorProfileTests · ColorExplanation": ["A-06"],
    "ColorProfileTests · ColorFeedback": ["A-07"],
    "ColorProfileTests · ColorQuestionnaire": ["A-03"],
    "ColorProfileTests · ColorType": ["A-06"],
    "ColorProfileTests · OutfitEngine · palette weight": ["H-01"],
    "CutoutRulesTests": ["K-01", "K-02"],
    "ItemDetailTests": ["K-07"],
    "MigrationTests": ["Q-02"],
    "PersistenceTests": ["Q-02"],
    "OtherOutfitsTests": ["H-02"],
    "OutfitEngineTests": ["H-01", "Q-03"],
    "EngineAnalysisTests": ["H-01", "H-03", "Q-03"],
    "ScoringRulesTests": ["H-01", "Q-03"],
    "KeptOutfitTests": ["H-01", "P-03"],
    "OutfitTitleTests": ["H-05"],
    "ShareCardTests": ["P-06"],
    "RainForecastTests": ["H-01", "P-03"],
    "SelfieAnalysisTests": ["A-02"],
    "SuggestionTests": ["K-03"],
    "TodayTests · Greeting": ["H-01"],
    "TodayTests · StarterChecklist": ["K-06", "Q-03"],
    "WardrobeFilterTests": ["K-05"],
    "ArchitectureTests": ["Q-02"],
    "WardrobeRepositoryTests": ["K-03", "K-08", "K-09", "H-03", "Q-02"],
    "WardrobeStatsTests": ["E-02", "E-03"],
    "WearTrackerTests": ["H-03"],
    "ColorAnalysisServiceTests": ["A-02"],
    "ColorProfileStoreTests": ["A-06", "P-01"],
    "CutoutServiceTests": ["K-01", "K-02"],
    "ImageStoreTests": ["Q-02"],
    "ItemAnalysisServiceTests": ["K-03"],
    "TodayStoreTests": ["H-02"],
    "WeatherTests": ["P-03"],
    "WeatherSettingsTests": ["A-01", "P-03"],
    "CameraAccessTests": ["K-01"],
    "SelfieEntryTests": ["A-01", "A-04"],
    "CategoryLearningTests": ["K-03"],
    "CategoryLearningStoreTests": ["K-03", "P-01"],
    "ItemValidationTests": ["K-03", "K-08"],
    "PlaceQueryTests": ["P-03"],
    "ViewRulesTests": ["H-05", "K-07", "K-09"],
    "ContrastTests": ["Q-01", "P-05"],
    "TypographyTests": ["Q-01", "P-05"],
    "MotionAuditTests": ["Q-01", "P-05"],
    "LaunchScreenTests": ["P-05"],
}

# Unit tests whose name contains this text (case-insensitive) count for these requirements too.
UNIT_NAME = {
    "consent": ["A-01"],
    "the running step": ["A-05"],
    "undo right after saving": ["K-04"],
    "snow picks exactly": ["P-03"],
}

# UI tests: "Class.testName" or "Class" for every test of a class.
UI = {
    "AccessibilityUITests": ["Q-01"],
    "AccessibilityLargeTextUITests": ["Q-01"],
    "AppearanceUITests": ["P-05"],
    "EntdeckenUITests": ["E-01"],
    "HeuteUITests.testWearOutfitAndUndo": ["H-01", "H-03", "Q-03"],
    "HeuteUITests.testColorProfilePrompt": ["H-04"],
    "HeuteUITests.testStaleAndMissingWeather": ["P-03"],
    "HeuteUITests.testMenuKeepsTapWhileToastGoes": ["H-05", "K-09"],
    "JourneyUITests.testCriticalJourney": ["A-01", "A-03", "A-06", "K-03", "H-01", "H-03", "P-01", "Q-03"],
    "KalenderUITests": ["P-04"],
    "KomponentenUITests": ["Q-01"],
    "OnboardingUITests.testQuestionnairePath": ["A-01", "A-03", "A-06", "A-07"],
    "OnboardingUITests.testCloseOnEveryStep": ["A-01"],
    "OnboardingUITests.testCloseEarlyKeepsTheLocationUnasked": ["A-01", "P-03"],
    "OutfitUITests.testChooseOtherOutfit": ["H-02"],
    "OutfitUITests.testOutfitDetailFromHeute": ["H-05", "H-02"],
    "OutfitUITests.testWearFromItemDetail": ["H-05", "K-07"],
    "OutfitUITests.testWhySheet": ["H-02"],
    "OutfitUITests.testShareOutfit": ["P-06"],
    "OutfitUITests.testOutfitStaysWhenTheWeatherChanges": ["H-01", "P-03"],
    "OutfitUITests.testOutfitWithoutAccessory": ["H-01", "H-03", "H-05"],
    "PrivacyUITests.testDeleteColorProfile": ["P-01"],
    "PrivacyUITests.testDeleteAllData": ["P-01"],
    "PrivacyUITests.testSameStatusEverywhere": ["P-02", "P-03"],
    "PrivacyUITests.testDamagedStoreCanBeRecovered": ["P-01", "Q-02"],
    "SelfieUITests.testSelfiePath": ["A-02"],
    "SelfieUITests.testInterruptedAnalysis": ["A-05"],
    "SelfieUITests.testCameraDenied": ["A-04"],
    "StatistikUITests.testEmptyStateThenStatistics": ["E-02", "E-03"],
    "StatistikUITests": ["E-02"],
    "WardrobeUITests.testAddItemManually": ["K-03", "K-04", "K-06", "Q-02"],
    "WardrobeUITests.testAddItemWithDetails": ["K-03", "K-05", "K-07"],
    "WardrobeUITests.testAddItemWithPhoto": ["K-01", "K-04"],
    "WardrobeUITests.testAddSeveralPhotos": ["K-01", "K-04"],
    "WardrobeUITests.testSearchAndFilter": ["K-05"],
    "WardrobeUITests.testRemovePhoto": ["K-08"],
    "WardrobeUITests.testFastTypingKeepsEveryLetter": ["K-03", "K-08"],
    "NameFieldLargeTextUITests": ["Q-01", "K-03", "K-08"],
    "LayoutScreenshotUITests": ["P-05"],
    "WardrobeUITests.testWearAndEditItem": ["K-07", "K-08"],
    "WardrobeUITests.testColoursOfAnItem": ["K-07"],
    "WardrobeUITests.testArchiveAndUndo": ["K-09"],
    "WardrobeUITests.testRestoreFromArchive": ["K-09"],
    "WardrobeUITests.testMenuKeepsTapWhileToastGoes": ["K-09"],
    "WardrobeUITests.testReplacePhotoAndDeleteFromArchive": ["K-02", "K-08", "K-09"],
    "WardrobeUITests.testFullItemCycle": ["K-03", "K-07", "K-08", "K-09", "H-03", "E-02"],
    "WardrobeUITests.testDeleteItemThatIsOpenOnHeute": ["K-07", "K-09"],
    "WardrobeUITests.testOnlyArchivedItems": ["K-09", "Q-03"],
}

# Manual checks: device test T1–T11 (docs/beleg/geraetetest.md, all passed on 20 Dec 2026), and the
# sections of "Open device tests" in docs/status.md that T1–T11 did not cover.
MANUAL = {
    "A-01": "Gerät: Onboarding Teil A",
    "A-02": "✓ Gerätetest T7 (Selfie, 20.12.2026)",
    "A-04": "✓ Gerätetest T6 (20.12.2026)",
    "A-05": "Gerät: Onboarding Teil B (App während 05 beenden)",
    "H-02": "Gerät: Andere Outfits (über Mitternacht)",
    "K-01": "✓ Gerätetest T3 (Kamera und Freistellen, 20.12.2026)",
    "K-02": "Gerät: PR #41 (unruhiges Motiv)",
    "K-03": "✓ Gerätetest T4 (Kategorie lernt) und T9 (VoiceOver), 20.12.2026",
    "K-04": "Gerät: PR #42",
    "K-08": "✓ Gerätetest T5 (Foto entfernen, 20.12.2026)",
    "P-01": "✓ Gerätetest T11 (20.12.2026)",
    "P-02": "Gerät: #25 / #26 (Standort in iOS ablehnen)",
    "P-04": "✓ Gerätetest T2 (abgewählte Kalender, 20.12.2026)",
    "P-05": "✓ Gerätetest T10 (Dunkelmodus, 20.12.2026); offen: Kontrast, Bewegung reduzieren",
    "Q-01": "✓ Gerätetest T9 (VoiceOver) und T10 (größte Schrift), 20.12.2026",
    "P-03": "✓ Gerätetest T1 (Wetter, 20.12.2026)",
    "P-06": "✓ Gerätetest T8 (Teilen, „Bild sichern“, 20.12.2026)",
    "Q-02": "Gerät: Q-02 (#33) Update über ältere Version",
}

# Critical flows from the Beleg brief.
FLOWS = [
    ("Onboarding", ["A-01", "A-03", "A-06", "A-07"],
     ["OnboardingUITests.testQuestionnairePath", "OnboardingUITests.testCloseOnEveryStep", "JourneyUITests.testCriticalJourney"]),
    ("Teil hinzufügen", ["K-01", "K-03", "K-04"],
     ["WardrobeUITests.testAddItemManually", "WardrobeUITests.testReplacePhotoAndDeleteFromArchive", "JourneyUITests.testCriticalJourney"]),
    ("Teil anlegen, anzeigen, bearbeiten, löschen (P2)", ["K-03", "K-07", "K-08", "K-09"],
     ["WardrobeUITests.testFullItemCycle", "WardrobeUITests.testWearAndEditItem", "WardrobeUITests.testDeleteItemThatIsOpenOnHeute"]),
    ("Outfit des Tages", ["H-01", "H-03"],
     ["HeuteUITests.testWearOutfitAndUndo", "JourneyUITests.testCriticalJourney"]),
    ("Alle Daten löschen", ["P-01"],
     ["PrivacyUITests.testDeleteAllData", "JourneyUITests.testCriticalJourney"]),
]
E2E = "JourneyUITests.testCriticalJourney"
CRUD = "WardrobeUITests.testFullItemCycle"


def swift_files(folder):
    for path, _, names in os.walk(folder):
        for name in sorted(names):
            if name.endswith(".swift"):
                yield os.path.join(path, name)


def requirements():
    text = open(os.path.join(ROOT, "docs", "anforderungen.md"), encoding="utf-8").read()
    result, priority = [], None
    for line in text.splitlines():
        m = re.match(r"## (Muss|Soll|Kann)", line)
        if m:
            priority = m.group(1)
        m = re.match(r"### \[([A-Z]-\d\d)\] (.+)", line)
        if m and priority:
            result.append((m.group(1), m.group(2), priority))
    return result


def unit_tests():
    """(package, file, suite, name, ids) for every @Test. The name is the display name, or the
    function name for a test without one (`@Test func …`, `@Test(arguments: …)`)."""
    for package in ["VestireCore", "VestireServices", "DesignSystem"]:
        for path in swift_files(os.path.join(ROOT, "Packages", package, "Tests")):
            file = os.path.basename(path)[:-6]
            suite, pending, name = None, False, None
            for line in open(path, encoding="utf-8"):
                if line.strip().startswith("//"):
                    continue
                m = re.search(r'@Suite\("([^"]+)"', line)
                if m:
                    suite = m.group(1)
                if "@Test" in line:
                    pending, name = True, None
                if pending and name is None:
                    m = re.search(r'(?:@Test\(|^)\s*"((?:[^"\\]|\\.)*)"', line)
                    if m:
                        name = m.group(1)
                m = re.search(r"\bfunc (\w+)\(", line)
                if pending and m:
                    pending = False
                    name = name or m.group(1)
                    ids = set(ID.findall(name)) | set(ID.findall(suite or ""))
                    ids |= set(UNIT.get(f"{file} · {suite}", UNIT.get(file, [])))
                    for text, extra in UNIT_NAME.items():
                        if text in name.lower():
                            ids |= set(extra)
                    yield package, file, suite, name, ids


def ui_tests():
    """(Class.testName, ids) for every UI test."""
    for path in swift_files(os.path.join(ROOT, "VestireUITests")):
        if "/Support/" in path:
            continue
        cls = os.path.basename(path)[:-6]
        text = open(path, encoding="utf-8").read()
        names = re.findall(r"func (test\w+)\(", text)
        # A subclass in the same file runs all tests of its parent again (e.g. at the largest text size).
        for name in [cls] + re.findall(r"class (\w+): " + cls + r"\b", text):
            for test in names:
                full = f"{name}.{test}"
                yield full, set(UI.get(full, UI.get(name, [])))


def main():
    reqs = requirements()
    units, uis = list(unit_tests()), list(ui_tests())
    by_unit, by_ui = collections.defaultdict(list), collections.defaultdict(list)
    unmapped = []
    for package, file, suite, name, ids in units:
        for i in ids:
            by_unit[i].append(f"{file} · {name}")
        if not ids:
            unmapped.append(f"{package}: {file} · {name}")
    for full, ids in uis:
        for i in ids:
            by_ui[i].append(full)
        if not ids:
            unmapped.append(f"UI: {full}")

    def cell(items, limit=4):
        if not items:
            return "–"
        shown = ", ".join(f"`{x}`" for x in sorted(items)[:limit])
        return shown + (f" und {len(items) - limit} weitere" if len(items) > limit else "")

    lines = [
        "# Testmatrix (V2)",
        "",
        "Erzeugt mit `python3 scripts/testmatrix.py` aus den Testnamen im Repository; nicht von Hand bearbeiten.",
        "",
        f"**Bestand:** {len(units)} Unit-Tests (Swift Testing, Pakete VestireCore, VestireServices, DesignSystem), "
        f"{len(uis)} UI-Tests (XCUITest). Manuelle Tests: Gerätetest T1–T11 am 20.12.2026 ([geraetetest.md](geraetetest.md)), weitere offene Punkte in „Open device tests“ in `docs/status.md`.",
        "",
        f"**End-to-End-Test der kritischen Journey:** `{E2E}` – Onboarding mit Fragebogen → drei Teile hinzufügen "
        "→ Outfit des Tages → Anziehen → Alle App-Daten löschen → die App beginnt wieder beim Onboarding.",
        "",
        f"**Anlegen, anzeigen, bearbeiten, löschen (P2):** `{CRUD}` – der ganze Weg eines Teils, siehe `crud.md`.",
        "",
        "Status: ✅ Unit- und UI-Test · 🟡 nur eine Testart · ❌ ohne Test · ⏸ nicht umgesetzt (Kann).",
        "",
        "## Anforderungen",
        "",
        "| ID | Anforderung | Prio | Unit-Tests | UI-Tests | Manueller Test | Status |",
        "|---|---|---|---|---|---|---|",
    ]
    missing = []
    for rid, title, prio in reqs:
        u, i = by_unit.get(rid, []), by_ui.get(rid, [])
        if prio == "Kann" and not u and not i:
            status = "⏸"
        elif u and i:
            status = "✅"
        elif u or i:
            status = "🟡"
        else:
            status = "❌"
            missing.append(f"{rid} ({prio})")
        ui_cell = cell(i).replace(f"`{E2E}`", f"**`{E2E}`**")
        lines.append(
            f"| {rid} | {title} | {prio} | {len(u)}: {cell(u, 3)} | {len(i)}: {ui_cell} | {MANUAL.get(rid, '–')} | {status} |"
        )
    lines += ["", "## Kritische Abläufe", "", "| Ablauf | Anforderungen | UI-Tests | Status |", "|---|---|---|---|"]
    names = {full for full, _ in uis}
    for flow, ids, tests in FLOWS:
        present = [t for t in tests if t in names]
        shown = ", ".join(f"**`{t}`**" if t in (E2E, CRUD) else f"`{t}`" for t in present) or "–"
        lines.append(f"| {flow} | {', '.join(ids)} | {shown} | {'✅' if E2E in present or CRUD in present else '🟡' if present else '❌'} |")
    lines += ["", "## Ohne Test", ""]
    lines += [f"- {m}" for m in missing] or ["- Keine Muss- oder Soll-Anforderung ohne Test."]
    lines += [
        "",
        "## Hinweise zu A-04, K-01, K-04, K-05",
        "",
        "- **A-04:** Unit-Test `SelfieEntryTests` (welcher Screen vor dem Selfie kommt) und UI-Test `SelfieUITests.testCameraDenied`. Die abgelehnte Kamera auf einem echten iPhone prüft der Gerätetest T6 (20.12.2026, bestanden, [geraetetest.md](geraetetest.md)).",
        "- **K-01:** UI-Test `WardrobeUITests.testAddItemWithPhoto` mit dem Beispielfoto. Der Simulator hat keine Kamera, und Vision stellt dort nicht frei, deshalb endet der Test dort im Weg „Ohne Freistellen“. Kamera und Freistellung mit einem echten Kleidungsstück prüft der Gerätetest T3 (20.12.2026, bestanden).",
        "- **K-04:** Unit-Test „Undo right after saving removes the new item and its photo file“ in `WardrobeStoreTests`; „Rückgängig“ selbst in `WardrobeUITests.testAddItemWithPhoto`.",
        "- **K-05:** Logik in `WardrobeFilterTests`, Oberfläche in `WardrobeUITests.testSearchAndFilter` (Suche, Kategorie, Farbe, Saison, Trefferzahl, keine Treffer).",
    ]
    lines += ["", "## Tests ohne Anforderung", ""]
    lines += [f"- {m}" for m in sorted(unmapped)] or ["- Keine."]
    lines.append("")
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    open(OUT, "w", encoding="utf-8").write("\n".join(lines))
    print(f"{len(units)} unit tests, {len(uis)} UI tests, {len(unmapped)} unmapped, missing: {missing or 'none'}")
    return 1 if any("Muss" in m for m in missing) else 0


if __name__ == "__main__":
    sys.exit(main())
