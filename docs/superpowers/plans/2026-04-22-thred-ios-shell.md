# Thrēd iOS Shell (Phase 3A) — Implementation Plan

> **For agentic workers:** sequel to `2026-04-22-thred-foundation.md`. Executes inline with Julien present.

**Goal:** ship a running iOS app that onboards a user in under 90s, accepts a daily check-in (3 sliders + life-event chip + optional journal), persists it via SwiftData, and exposes a dev button to load the 14-day demo seed. No Claude calls, no network, no mlVAR triggered from the UI yet — those land in Phase 3B.

**Architecture:**
- New SPM target `ThredDesign` at repo root: colour tokens, typography, spacing constants, SwiftUI `Color` / `Font` / view-modifier helpers — reusable by a future web/pitch surface.
- SwiftData `@Model` classes live in the iOS **app target** (`Thred/Thred/Persistence/`). A `SwiftDataMapping` type round-trips between `ThredPersistence` value types and the `@Model` classes. The app never passes `@Model` objects outside the persistence boundary.
- SwiftUI tab shell; per-feature folders `Onboarding/`, `CheckIn/`, `Settings/`, with views kept focused and accessible.
- App state: `@Environment(\.modelContext)` everywhere we need to read/write; `@Query` for time-based lists.
- UserDefaults flag `hasCompletedOnboarding` gates the first launch into onboarding.

**Tech Stack:** Swift 6, SwiftUI, SwiftData, + the existing Thred* SPM targets.

**Choices ratified by Julien at 11:00 on 2026-04-22:**
1. Design tokens in a new SPM module — not in the app — for reusability.
2. SwiftData models live in the app target — not in an SPM module — because SwiftData is tightly coupled to SwiftUI lifecycle and `ModelContainer` setup.
3. No UI snapshot/XCTest bundle for Phase 3A. Mapping logic **is** tested via a small app-target test bundle (`ThredTests`) but SwiftUI views are validated at the simulator.

---

## Task ordering (execute top-to-bottom, commit after each)

### Task A — ThredDesign module
- New SPM target `ThredDesign` + test target `ThredDesignTests`.
- `Tokens.swift`: colour palette (ink, indigo, coral, paper, paper-2, rule, mute) with light/dark variants. Typography scale (display, title, body, caption) with proper SF Pro sizes + tracking. Spacing, radius, hit-target minima.
- `Color+Thred.swift`: `Color.thredInk`, `.thredCoral`, etc., built from hex literals. Resolves against the environment `colorScheme`.
- `Font+Thred.swift`: `Font.thredDisplay()`, `.thredTitle()`, `.thredBody()`, `.thredCaption()`.
- Tests: hex values are exact, dark-mode inversions correct, typography sizes match `design-system.md §3`.

### Task B — SwiftData `@Model` classes + mapping
- `Thred/Thred/Persistence/CheckInEntity.swift`, `SymptomItemEntity.swift`, `NetworkSnapshotEntity.swift`, `NetworkEdgeEntity.swift`, `ShareEventEntity.swift`.
- `Thred/Thred/Persistence/SwiftDataMapping.swift`: factory initialisers and conversion helpers (e.g. `CheckInEntity(from: CheckIn)` + `func toValue() -> CheckIn`).
- App-target test bundle `ThredTests` with a mapping round-trip test using an in-memory `ModelContainer`.

### Task C — F1 4-tab shell
- `Thred/Thred/ThredApp.swift` wires the `ModelContainer` with all entity types.
- `Thred/Thred/RootView.swift`: `TabView` with Today / Trends / Network / Settings. Gated by onboarding state.
- Placeholder views for Trends, Network.

### Task D — F4 Daily check-in
- `Thred/Thred/CheckIn/TodayView.swift`: the main check-in surface. Three sliders (mood, sleep, rumination) — rotation will come in Phase 3B with Claude. Life-event chips. Optional `TextField` for journal. Save button inserts a `CheckInEntity` into the context.
- After save, transition to a "completed today" state showing scores + timestamp, so the view isn't a wall of reset sliders.

### Task E — F3 Onboarding 5 screens
- `Thred/Thred/Onboarding/OnboardingView.swift`: `TabView` with `.page` style, 5 screens.
- Final screen "Begin your first check-in" sets `hasCompletedOnboarding = true` in UserDefaults and pops to root.

### Task F — F13 Demo seed loader in Settings
- `Thred/Thred/Settings/SettingsView.swift`: app info section + dev tools section.
- "Load 14-day demo seed" button calls `DemoSeed.load()` and inserts converted `CheckInEntity`s.
- "Delete all check-ins" button with confirmation dialog.

### Task G — Sanity + commit + handoff refresh
- Full `swift test` pass + iOS Simulator build pass.
- Commit by feature (6 commits total for Phase 3A) or one "phase-3a: ios shell" if the diff is clean.
- Update `docs/HANDOFF-MORNING.md` with state at end of Phase 3A and pointers to Phase 3B.

Execution notes:
- Scheme `Thred` builds with `xcodebuild -project Thred/Thred.xcodeproj -scheme Thred -destination 'generic/platform=iOS Simulator' build`.
- SwiftData models require Xcode 15+ — satisfied (Xcode 26.4).
- The app supports iPhone, iPad, and Mac Catalyst per pbxproj `SUPPORTED_PLATFORMS` — we design for iPhone first per PRD.
