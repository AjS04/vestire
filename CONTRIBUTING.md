# Mitarbeiten an Vestire

Wir sind drei Leute, jede:r arbeitet mit dem eigenen KI-Account (Claude Code, ChatGPT Codex oder Gemini CLI) – aber immer im selben Repo und über Pull Requests.

## 1. Einrichten (einmalig, Mac mit Xcode 26)

```bash
git clone https://github.com/AjS04/vestire.git
cd vestire
./scripts/bootstrap.sh     # installiert XcodeGen, fragt deine Team-ID, öffnet Xcode
```

In Xcode ein iPhone-Simulator wählen, **⌘R** startet die App, **⌘U** die Tests.
Deine Apple-Team-ID steht in `Config/Local.xcconfig` (wird nicht eingecheckt).

## 2. Wer macht was

| Person | Module | Issues |
|---|---|---|
| **@AjS04** (Lead) | Heute, Outfit-Engine, Design-System, Integration, Reviews | #9, #12, #34 · Review aller PRs |
| **@Phxn-tom** | Kleiderschrank, Entdecken & Statistik | #19, #20, #21 · #22, #23, #24 |
| **@Jitvan25** | Profil & Datenschutz, Barrierefreiheit | #25, #26, #28, #29 · #32 |

Gemeinsamer Code gehört dem Lead: `Packages/DesignSystem`, `VestireCore/Engine`, `VestireCore/Models` (SwiftData-Schema), `project.yml`, `docs/status.md`, `docs/design-specs.md`. Brauchst du dort eine Änderung, mach sie im eigenen PR klein und erkläre sie – der Lead reviewt. Die Zuständigkeiten stehen auch in `.github/CODEOWNERS`.

## 3. Ablauf pro Issue

1. `git checkout main && git pull && xcodegen`
2. Neuer Branch: `feature/<issue>-<kurzname>`, z. B. `feature/19-kleidungsdetail`
3. Bauen, testen (⌘U), Hell + Dunkel prüfen
4. Pull Request gegen `main`, im Text `Closes #<nr>`, Vorlage ausfüllen, Screenshots anhängen
5. CI muss grün sein, eine Person reviewt, dann mergen
6. Nach dem Merge: alle anderen `git pull && xcodegen`

Ein Issue = ein PR. Kleine PRs werden schneller gereviewt und machen weniger Konflikte.

## 4. Mit deiner KI arbeiten

Die Regeln für Coding-Agenten stehen in **`CLAUDE.md`**. `AGENTS.md` (Codex) und `GEMINI.md` (Gemini CLI) zeigen auf dieselbe Datei – bitte nur `CLAUDE.md` bearbeiten.

Erste Nachricht an deine KI, z. B.:

> Read CLAUDE.md, CONTRIBUTING.md and docs/status.md. Then work on issue #19 on a new branch feature/19-kleidungsdetail. Follow docs/design-specs.md and the reference images in docs/figma-reference/. Build, run all tests and check Light + Dark before opening the PR.

Wichtig:
- Eigener Account, eigene Zugangsdaten – keine Accounts teilen.
- Keine Pakete hinzufügen, kein SwiftData-Schema und keine Engine-Regeln ändern, ohne vorher im Team zu fragen.
- Am Ende jedes PRs: deine Zeile in `docs/status.md` → „Team“ aktualisieren (nur deine eigene Zeile, dann gibt es keine Konflikte).

## 5. Konflikte vermeiden

- `Vestire.xcodeproj` wird nicht eingecheckt – Projektänderungen nur über `project.yml`.
- Neue Dateien nur in deinem Modulordner (`Vestire/Features/<Modul>/`) oder im passenden Package.
- Vor dem PR: `git pull --rebase origin main`, dann noch einmal bauen und testen.
