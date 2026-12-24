# Vestire — instructions for coding agents

> **Start here:** read `docs/status.md` for what is done, what comes next and the deadlines, and `CONTRIBUTING.md` for who owns which module.
>
> This file is shared by all coding agents: `AGENTS.md` (Codex) and `GEMINI.md` (Gemini CLI) are symlinks to it. Edit only `CLAUDE.md`.

Vestire is an iOS wardrobe and outfit app (HSZG student project). The app's UI copy is **German**; code, comments and commit messages are in **English**.

## Stack
- Swift 6 (strict concurrency), SwiftUI, deployment target iOS 26
- SwiftData for all persistence. No backend, no login, no cloud sync.
- Vision for cut-out (`VNGenerateForegroundInstanceMaskRequest`), classification and face landmarks
- EventKit (calendar), Bright Sky API (`https://api.brightsky.dev`) via `URLSession`
- No analytics in v1 (decision R10) — no TelemetryDeck or other third-party SDKs
- Tests: Swift Testing (`@Test`, `#expect`); XCUITest only for 2–3 critical flows

## Structure
- `Vestire/` — app target: features only (Onboarding, Heute, Kleiderschrank, Entdecken, Profil). Views + `@Observable` view models.
- `Packages/DesignSystem` — colour tokens, typography, reusable components (VButton, ReasonChip, cards). No business logic.
- `Packages/VestireCore` — SwiftData models, `OutfitEngine` (pure function, no I/O), season mapping, reason texts.
- `Packages/VestireServices` — everything that touches the platform or network (Vision, weather, calendar, image store, delete-all).
- Dependency rule: Features → DesignSystem / Core / Services; Services → Core. Core imports nothing from the other packages.

## Rules
- Never hard-code colours or font sizes in views: use DesignSystem tokens. Every token has Light and Dark values.
- Every new view and component gets a `#Preview` in Light **and** Dark mode.
- Files in `Vestire/Features` never use SwiftData: no `import SwiftData`, `@Query`, `modelContext` or `ModelContext`. Every screen with data has a view model that reads and changes items and wear entries through `WardrobeRepository`; the view only shows its state and calls its methods. `ArchitectureTests` checks the first part.
- Images are stored as files on disk; SwiftData stores only the file name.
- All user data stays on the device. Do not add analytics events that contain wardrobe content.
- There is no purchase price field (Kaufpreis was removed from the design on purpose).
- Keep each change small and scoped to one GitHub issue; add or update tests for logic in VestireCore.
- Do not edit the `.xcodeproj` by hand when a Swift package change achieves the same thing.

## Design source
Figma file `z1eEpZCqt8s9ExWdb9g64T`, pages "Vestire v2" (light), "Vestire v2 · Dunkel" (dark), "Components v2". Brand colour: ink blue `#2F4F86` on warm off-white.
