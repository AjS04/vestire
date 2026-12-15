# Beiträge

Stand: 15.12.2026, Branch `main` (97 Commits, 522 geänderte Dateien) und GitHub (`AjS04/vestire`). Erhoben mit `git log` und `gh`; die Befehle stehen unten.

## Pro Person

| Person (GitHub) | Git-Identitäten | Commits (ohne Merges) | Merge-Commits | Pull Requests erstellt / gemergt / offen | Issues erstellt | Reviews | Dateien geändert | Zeilen + / − |
|---|---|---|---|---|---|---|---|---|
| Sandeep (@AjS04) | `AjS04`, `Sandeep` (GitHub), `Mac` (Laptop „Sandeeps-MacBook“) | 59 (8 + 3 + 48) | 38 | 36 / 31 / 5 | 40 | 0 | 522 | +28 224 / −2 719 |
| @Phxn-tom | – | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| @Jitvan25 | – | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

Die Identität `Mac` ist die lokale Git-Einstellung auf Sandeeps Laptop; ihre Commits laufen über dieselben Pull Requests von @AjS04. 58 der 97 Commits sind mit Claude Code entstanden (`Co-Authored-By`-Zeile, siehe `quellen-und-ki.md`).

## Geänderte Dateien nach Bereich (Commits ohne Merges)

| Bereich | `AjS04` | `Mac` | `Sandeep` |
|---|---|---|---|
| `docs/` (davon die meisten Screenshots) | 2 | 277 | 3 |
| `Vestire/` (App) | 16 | 81 | – |
| `Packages/VestireCore` | 11 | 46 | – |
| `Packages/VestireServices` | 3 | 48 | – |
| `Packages/DesignSystem` | 8 | 30 | – |
| `VestireUITests/` | – | 13 | – |
| `.github/`, `scripts/`, Projektdateien (README, project.yml, …) | 7 | 4 | 7 |

## Befehle

```bash
git log main --author='^Mac' --no-merges --format= --numstat        # Zeilen und Dateien je Identität
git log main --author='^Mac' --no-merges --oneline | wc -l          # Commits
gh pr list --state all --limit 200 --json author,state              # Pull Requests
gh issue list --state all --limit 300 --json author,assignees       # Issues
gh api repos/AjS04/vestire/pulls/<nr>/reviews                        # Reviews je PR
```

**Hinweis:** Die Zahlen bilden nur ab, was in Git und GitHub liegt. Arbeit außerhalb davon (Figma, Besprechungen, Tests auf Geräten) erscheint hier nicht.
