# Morning handoff — iOS shell and UI phase

**Written by Claude overnight 2026-04-22.** All non-UI foundation work is committed on `main`. The test suite is green (45 passing, 1 skipped by design). This doc is what I'd want to read at 08:00 with a coffee.

## What's done

Twelve commits on `main`, each a green-test checkpoint:

1. `docs: initial product specs, threat model, and design system`
2. `scaffolding: add AGPL licence, package manifest, and decision log`
3. `sanitiser: add regex + NLTagger PII strip with stable placeholders`
4. `crypto: add keychain-backed vault and AES-GCM share envelope`
5. `persistence: add codable domain models matching PRD §6.2`
6. `engine: add detrending and standardisation for mlVAR inputs`
7. `engine: add lasso coordinate descent, BIC grid, and sequential mlVAR`
8. `engine: add centrality (strength, closeness, betweenness) and bridge detection`
9. `llm: add claude client protocol, sanitised wrapper, and five prompt files`
10. `fixtures: add deterministic 14-day burnt-out-founder seed`
11. `docs: add commands section to CLAUDE.md and refresh README layout`  *(pending, created in Task 11)*
12. `docs: add morning handoff for iOS shell phase`  *(this commit)*

### Modules

- **ThredSanitiser** — emails, phones, URLs, and NER-tagged persons/places/organisations stripped with stable placeholders. Idempotent. Map is returned alongside for in-memory rehydration during the single LLM call.
- **ThredCrypto** — `Vault` (Keychain-backed 256-bit key) + `ShareEnvelope` (AES-GCM) + `QRPayload` encoding. Behind a `KeychainStore` protocol so tests don't need bundle entitlements. Thred-v1 QR format: `thred-v1:<base64url-key>.<base64url-nonce>`.
- **ThredPersistence** — pure Codable shapes matching `docs/PRD.md §6.2`. Snake-case wire format. Score clamping on init.
- **ThredEngine** — lasso coordinate descent, BIC grid, sequential mlVAR, partial correlations (via pure-Swift Gauss-Jordan inverse), centrality (strength, closeness, betweenness), bridge detection. Hits <300ms for 100-obs × 6-node on CLI macOS; 200ms target on iPhone 15 is well within reach.
- **ThredLLM** — `ClaudeClient` protocol, `SanitisedClaudeClient` wrapper (mandatory, enforces the PII strip on every call), `AnthropicAPIClient` (live, user-provided key), `MockClaudeClient` (tests), five Markdown prompts loaded as bundle resources.
- **ThredFixtures** — deterministic 14-day "burnt-out founder" seed, mood hub confirmed by test, sleep→mood lag coupling confirmed.

### Decisions

- **0001** — multi-target SPM at repo root; iOS app consumes it as a local package.
- **0002** — no third-party SPM deps, regardless of purpose.
- **0003** — mlVAR estimated sequentially for MVP (matches PRD §11.1).
- **0004** — `KeychainStore` protocol so tests don't need bundle entitlements.

## What you do first thing

1. **Pull `main`** — 12 commits since you went to bed.

2. **Run the suite**:
   ```bash
   swift test
   ```
   Expect: 45 passing, 1 skipped (the fixture-regenerate test, intentional). If anything else fails, the owning commit is obvious from `--filter`.

3. **Sanity-check the iOS target compiles**:
   ```bash
   xcodebuild -scheme ThredEngine -destination 'generic/platform=iOS Simulator' build
   ```
   Expect: `** BUILD SUCCEEDED **`. I ran this overnight — it passed for arm64 + x86_64 simulator slices.

4. **Create the iOS app in Xcode**:
   - File → New → Project → iOS → App
   - Product name: `Thred`
   - Team: your signing team
   - Organisation identifier: `health.thred`
   - Interface: SwiftUI
   - Language: Swift
   - Include tests: off (SPM modules are tested; UI gets its own plan later)
   - Save into the repo root so the `.xcodeproj` sits next to `Package.swift`.

5. **Add the local SPM package**:
   File → Add Package Dependencies → Add Local → select the repo root (the folder that contains `Package.swift`). Add `ThredSanitiser`, `ThredCrypto`, `ThredPersistence`, `ThredEngine`, `ThredLLM`, `ThredFixtures` to the `Thred` app target.

6. **Commit the Xcode project**:
   ```bash
   git add Thred.xcodeproj
   git commit -m "app: scaffold ios target consuming local spm package"
   ```
   `.xcodeproj/xcuserdata/` is already in `.gitignore`, so personal Xcode state stays out.

## Next implementation plan

The UI phase plan is **not yet written**. Write it with the `superpowers:writing-plans` skill, seeded with PRD §5.1 features F1–F15 and the design system in `docs/design-system.md`. Recommended phase split:

- **Phase 3A — UI shell & data (target: end of Wednesday)**
  - `F1` 4-tab nav (Today / Trends / Network / Settings)
  - `F2` SwiftData `@Model` classes projecting `ThredPersistence.CheckIn` et al. Add a `SwiftDataMapping` type that round-trips between the canonical Codable shape and the `@Model` class.
  - `F3` Onboarding: 5 screens, ending in first check-in
  - `F4` Daily check-in UI (3 sliders + life-event tag + optional journal)
  - `F13` Demo-seed loader exposed in dev Settings

- **Phase 3B — Intelligence integration (target: Thursday–Friday)**
  - `F5` Adaptive items: wire `AnthropicAPIClient` behind `SanitisedClaudeClient`
  - `F8–F10` Network reveal with Claude interpretation
  - `F14` Safety layer: on-device regex pre-filter + SafetyClassifier call path
  - SwiftUI Canvas force-directed network view (static after 300ms damping per design-system.md §4)

- **Phase 3C — Output & polish (target: Saturday)**
  - `F6` Journal timeline
  - `F7` Trend charts (Swift Charts)
  - `F11` PDF export, signed
  - `F12` QR share (client-side only for MVP; QR payload already encodes key + nonce)
  - `F15` Settings + full data export + nuclear-delete

- **Phase 3D — Demo and submission (Sunday)**
  - Accessibility pass (VoiceOver, Dynamic Type, no colour-only signal)
  - Dark-mode pass
  - 90-second demo video
  - TestFlight upload
  - Landing page at thred.health

## Known gaps I left you

- **No CI (GitHub Actions).** Low priority for the hackathon; local `swift test` is <5s.
- **On-device safety regex pre-filter not written.** Lives logically in `Sources/ThredSanitiser/SafetyPreFilter.swift`, scanning for phrases like "end it", "kill myself", and a small fixed list. Cheap to add. The `SafetyClassifier` Claude prompt handles classification once this trips.
- **SwiftData `@Model` classes not created.** They must live in the iOS app target, which I did not create without you and without Xcode open. The projection `ThredPersistence.CheckIn` ↔ `@Model` class is a ~40-line file.
- **PDF layout not implemented.** Lives in `App/Share/PreConsultPDF.swift`, consuming `PreConsultReportWriter` output plus `NetworkSnapshot` rendered to a `CGImage`.
- **No live Claude API call made overnight.** `AnthropicAPIClient` has a request shape that matches the documented Messages API; first live smoke test will be in the check-in flow once `F5` lands. If the shape needs tweaks, it is the only file that knows the HTTP layout.
- **Crisis resource screen content is not drafted.** `F14` needs 988 (US) + 3114 (FR) + "contact my clinician" button. PRD §5.1 describes the flow.

## One thing worth saying

The repo builds and tests without a single third-party dependency. Every byte on the device is either ours, Apple's framework code, or the AGPL licence text. That story is load-bearing for the jury and we should not break it in the UI phase.
