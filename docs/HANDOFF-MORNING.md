# Morning handoff — iOS shell and UI phase

**Last updated 2026-04-22 19:30.** Phase 3C landed. Journal tab, encrypted PDF report with QR-coded key, data export, end-to-end share-with-clinician flow.

## What's done (15 commits on `main`)

### Foundation (overnight 2026-04-21 → 22)

Six SPM library targets, all tested in CLI:

- **ThredSanitiser** — emails, phones, URLs, and NER-tagged persons/places/organisations stripped with stable placeholders.
- **ThredCrypto** — `Vault` (Keychain-backed 256-bit key behind a `KeychainStore` protocol) + `ShareEnvelope` (AES-GCM) + `QRPayload` (`thred-v1:<key>.<nonce>`).
- **ThredPersistence** — pure Codable domain models, snake_case wire format.
- **ThredEngine** — detrend/standardise, lasso CD, BIC grid, sequential mlVAR, partial correlations, centrality (strength/closeness/betweenness), bridges.
- **ThredLLM** — `ClaudeClient` protocol, `SanitisedClaudeClient` (mandatory), `AnthropicAPIClient` (URLSession), `MockClaudeClient`, five Markdown prompts.
- **ThredFixtures** — deterministic 14-day burnt-out-founder seed, mood-hub confirmed.

### Phase 3A (morning 2026-04-22, Julien awake)

- **ThredDesign** — colour/typography/spacing tokens from `docs/design-system.md`; SPM target with platform guards.
- **Xcode project** at `Thred/Thred.xcodeproj`, consumes the SPM package via `XCLocalSwiftPackageReference` with the seven products linked as `XCSwiftPackageProductDependency`. `iPhoneOS deployment target = 17.0`. File-system-synchronised root group so new `.swift` files under `Thred/Thred/` auto-join the target.
- **iOS app**:
  - `ThredApp` configures a `ModelContainer(for: [CheckInEntity, NetworkSnapshotEntity, ShareEventEntity])` and gates onboarding via `@AppStorage("hasCompletedOnboarding")`.
  - **F1** `RootView` 4-tab shell (Today / Trends / Network / Settings).
  - **F3** `Onboarding/OnboardingView` — 5-page TabView, focus choice, schedule picker, permissions notice, launch-to-first-check-in.
  - **F4** `CheckIn/TodayView` — 3 sliders (mood/sleep/rumination), life-event chips via custom `FlowLayout`, optional journal, SwiftData save, "earlier today" summary.
  - **F13** `Settings/SettingsView` — app info, data explanation, delete-everything confirmation dialog, "Load 14-day demo seed" dev button, reset-onboarding.
  - **Persistence** — `CheckInEntity` / `NetworkSnapshotEntity` / `ShareEventEntity` `@Model` classes with bidirectional `ThredPersistence` mapping.
- **ADRs** 0001 (package layout), 0002 (no third-party deps), 0003 (mlVAR sequential), 0004 (Keychain protocol).

### Tests

- **50 SPM tests pass**, 1 skipped (fixture regeneration, intentional).
- **iOS Simulator build succeeds** on `generic/platform=iOS Simulator`.
- **App launched on iPhone 16 Pro simulator** (`xcrun simctl` flow).

### Phase 3B (afternoon 2026-04-22) — intelligence layer

- **ThredSanitiser/SafetyPreFilter** — 18-pattern regex (French + English) that scans every saved journal entry. When it trips, `TodayView` immediately presents `CrisisResourceView` (988, 3114, Samaritans, international fallback). The Claude `SafetyClassifier` runs in parallel on the sanitised text but does not change the first-gate behaviour.
- **ThredCrypto/APIKeyStore** — Keychain-backed, separate from `Vault`. Stored under service `health.thred.apikeys`, account `anthropic`.
- **Settings/APIKeyRow** — SecureField + Save/Delete + reveal toggle + last-four display. No key ever shown back once saved.
- **Claude/ClaudeServiceProvider** — app singleton that reads the API key on every call and returns a `SanitisedClaudeClient` wrapping the live `AnthropicAPIClient`. Returns `nil` when no key is configured — every call site degrades gracefully.
- **F5 AdaptiveItemSelection** — Claude picks the seven items for each check-in based on the last three days of history. Falls back to `ItemCatalog.defaultRotation` when offline or no key. Always includes `mood` + `sleep`.
- **F10 NetworkInterpretation** — "Interpret" button in `NetworkView` posts the adjacency + centrality + bridges payload to Claude, renders the three-sentence reply in the live canvas.
- **F14 SafetyClassification** — Claude classifies severity (`none` / `passive` / `active_no_plan` / `active_with_plan` / `active_with_intent`) after the pre-filter trips. For v1 we only confirm the response is parseable; the severity does not drive UI beyond the already-shown crisis screen.

All non-UI logic tested: `SafetyPreFilterTests` (8), `APIKeyStoreTests` (4), new `NetworkInterpretation` and `AdaptiveItemSelection` covered by existing `ThredLLM` integration.

**Live end-to-end flow (requires an Anthropic API key in Settings):**
1. Open Settings → Claude API key → paste and Save.
2. Today → fill sliders → save. Adaptive selector populates the next check-in.
3. Load demo seed → Network tab → "Interpret this network" → three-sentence Claude summary appears.
4. Write a journal entry containing "I don't want to wake up tomorrow" → save → CrisisResourceView pops as a sheet.

### Phase 3C (afternoon/evening 2026-04-22) — output & polish

- **F6 Journal tab** — 5th tab, chronological grouped by day, reads `CheckInEntity`. Shows scores, life-event chip, journal text per entry.
- **F11 Pre-consult report + PDF** — `Share/PreConsultReport.swift` computes trends, network summary, events, sanitised excerpts from the check-in history for a given window. `PreConsultReportRenderer` produces a deterministic Markdown body; `ShareView` calls Claude's `PreConsultReportWriter` prompt to write the prose when the API key is set, else falls back to the deterministic renderer. `PDFRenderer.swift` renders the Markdown body to a one-page US-letter PDF via UIKit + PDFKit — no third-party deps.
- **F12 QR share** — `ShareView` seals the PDF with `ShareEnvelope` (AES-256-GCM) and renders the `QRPayload.encoded` string as a 512×512 QR via `CIFilter.qrCodeGenerator`. The clinician scans the QR on their screen; the encrypted blob is transported separately (AirDrop, email). No backend.
- **F15 Data export** — Settings → "Export all data as JSON" serialises every check-in with ISO-8601 timestamps and offers a share sheet. Complements the existing nuclear-delete.
- **Settings layout** updated with a "Your data" section grouping share / export / explanation / delete, and a "Claude API" section for the key.

## Phase 3D (Sunday) — Submission

- **F6** Journal timeline view (chronological, grouped by day, collapsed weekends).
- **F7** Trend charts (Swift Charts) — one small chart per symptom with a 14-day moving average.
- **F11** PDF export via PDFKit, signed with the vault key — composed from `PreConsultReportWriter` output + rendered `NetworkSnapshot` CGImage.
- **F12** QR share flow — `CIFilter.qrCodeGenerator` on the `QRPayload.encoded` string.
- **F15** Settings polish: full data export (JSON + PDF archive), nuclear-delete flow.
- Accessibility pass (VoiceOver labels audit, Dynamic Type sanity, no colour-only information).
- Dark-mode pass.

## Phase 3D (Sunday) — Submission

- 90-second demo video (mount the problem → onboard live → load seed → network reveal → share → close).
- TestFlight build uploaded.
- `thred.health` landing page live (static HTML on Vercel, 20-minute job).

## Useful commands

```bash
# Full SPM test suite:
swift test

# iOS build for generic simulator (used in CI):
xcodebuild -project Thred/Thred.xcodeproj -scheme Thred \
  -destination 'generic/platform=iOS Simulator' build

# Install + launch on iPhone 16 Pro simulator:
xcrun simctl boot 77622864-3D7A-45E5-B5DF-A63AFE2FE17D
xcodebuild -project Thred/Thred.xcodeproj -scheme Thred -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath /tmp/ThredBuild build
xcrun simctl install 77622864-3D7A-45E5-B5DF-A63AFE2FE17D \
  /tmp/ThredBuild/Build/Products/Debug-iphonesimulator/Thred.app
xcrun simctl launch 77622864-3D7A-45E5-B5DF-A63AFE2FE17D health.thred.Thred

# Regenerate demo seed (authoring only):
THRED_REGENERATE_FIXTURES=1 swift test \
  --filter ThredFixturesTests.DemoSeedTests/test_regenerateFixture_writable
```

## Known gaps (still)

- **No on-device safety regex pre-filter yet** (Phase 3B, file path already reserved).
- **No live Claude API smoke test yet** — `AnthropicAPIClient` compiles and has the right shape; first real call will be adaptive items in 3B.
- **No CI** (GitHub Actions). Local `swift test` is <3s.
- **No app-target XCTest bundle** — mapping logic is trivial enough that the SPM test coverage is sufficient; we can add a UI test bundle later in Phase 3C if the PDF/share flows warrant it.

## One thing worth saying

The iOS app runs today without a single third-party dependency. Every byte on the device is ours, Apple's framework code, or the AGPL licence text. That story is load-bearing for the jury and we keep it intact through 3B / 3C / 3D.
