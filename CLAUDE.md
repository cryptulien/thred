# CLAUDE.md — Thrēd

> Persistent instructions for Claude Code working on this repo. Read this **first**, every session.

---

## 1. What you are building

**Thrēd** is an open-source iOS app that builds a person's individual psychopathology network from short daily check-ins, runs entirely on-device, and lets the user share a clinician-ready report with their psychiatrist — only when and only what they choose.

**Before making any product decision**, read `docs/PRD.md`. It is the source of truth. If the PRD and this file disagree, the PRD wins and flag the contradiction.

**Scientific grounding**: `docs/literature.md` — the state of the art on digital mental-health tracking, the network theory of psychopathology (Borsboom), and the market gaps we are closing. Refer to it when a design question touches on measurement validity, EMA cadence, attrition, or scale selection.

**Visual reference**: `docs/mocks/mobile.html` (6 canonical iOS screens), `docs/mocks/website.html` (marketing site), `docs/mocks/screenshots/*.png`. Respect the **hierarchy, tone, density, and typographic system** — not necessarily the pixels.

---

## 2. Non-negotiable stack

| Layer | Choice |
|---|---|
| Platform | iOS 17+ · iPhone only (iPad after v1) |
| Language | Swift 6 · SwiftUI · structured concurrency |
| Persistence | SwiftData + encrypted SQLite (SQLCipher, 256-bit key in Keychain) |
| Numeric | Accelerate / vDSP (for mlVAR matrix ops) |
| Charts | Apple Swift Charts (native) |
| Network graph | SwiftUI Canvas + custom force-directed simulation |
| Crypto | CryptoKit + CommonCrypto |
| PDF | PDFKit + signed exports |
| LLM | Claude 4.7 Sonnet via Anthropic API (user's own key in Keychain for v1) |
| Tests | XCTest — mandatory on Engine/, Crypto/, Export/ |

**Explicitly forbidden**:
- ❌ No third-party analytics SDK (Firebase, Amplitude, Mixpanel, PostHog — none).
- ❌ No crash reporter (Sentry, Crashlytics — none).
- ❌ No third-party logging service.
- ❌ No user account, no email, no device fingerprint.
- ❌ No backend of any kind in v1. Zero server storage of user data.
- ❌ No network calls except to `api.anthropic.com` — and only after on-device sanitisation.

These are product rules, not oversights. If something requires breaking one, stop and ask.

---

## 3. Product rules (the tone test)

Before shipping UI copy or a feature, run it against these:

- **No gamification.** Streaks are shown; never celebrated. No confetti, no badges, no points. Evidence: gamification degrades retention in this population.
- **No emoji in chrome.** Emoji only inside user-authored content.
- **No chatbot register.** The app does not speak as "I". No "Hi! I'm Thrēd 🧠✨". Copy is direct, declarative, clinical-calm.
- **No diagnosis language.** The app never tells the user what they have. It shows the user their own data.
- **No Calm / Headspace / Daylio aesthetics.** Swiss, clinical, restrained. SF Pro on iOS, Inter on web. Deep indigo (#2B2D7A) + a single warm coral (#D85A30) for alerts. No gradients, no blur-for-decoration, no glow.
- **No dark patterns.** Every share, every data outflow is user-initiated and Face-ID-confirmed.
- **Accessibility is shipped, not deferred.** VoiceOver full support, Dynamic Type everywhere, no color-only information.

---

## 4. The five Claude-in-the-product layers

Claude is not a chatbot bolted on. It is connective tissue in five specific places. Treat each as a separate module with its own prompt file under `LLM/Prompts/`:

1. **`AdaptiveItemSelector`** — picks 3 EMA items from a fixed 16-item vocabulary based on the last 3 days of scores. Returns JSON.
2. **`NetworkInterpreter`** — takes adjacency matrix + centrality + bridges, returns a 3-sentence plain-English summary. No prescriptive advice.
3. **`JournalEntityExtractor`** — background. Extracts events, meds, triggers, symptoms from free-text. Tags attach to the check-in.
4. **`PreConsultReportWriter`** — generates the one-page clinical summary at share time. Deterministic temperature, templated.
5. **`SafetyClassifier`** — only runs **after** an on-device regex pattern matcher trips. Classifies SI severity (passive / active-with-plan / active-with-intent). Active-with-intent routes to crisis screen (988 US, 3114 FR).

**Input sanitisation is mandatory.** Before any journal text leaves the device, strip named entities on-device with a lightweight matcher. See `LLM/Sanitiser.swift` (you'll write this first).

---

## 5. The mlVAR engine (the scientifically differentiating piece)

Lives in `Engine/`. Fully on-device. Reference implementations to **cross-check against** (do not copy code): R `mlVAR` (Epskamp), `graphicalVAR`.

Algorithm (sequential for MVP — §11.1 of PRD):
1. Detrend each column (remove linear trend + person-mean).
2. For each symptom j, fit lag-1 regression of X_{t,j} on X_{t-1, 1..p} using cyclic coordinate descent with L1 penalty. λ by BIC on a small grid.
3. Assemble Φ matrix from coefficients.
4. Compute residual covariance → invert to partial correlations (contemporaneous network).
5. Centrality: strength, closeness, betweenness.
6. Bridge symptoms = top-2 closeness connecting 3+ neighbors (MVP heuristic).

**Tests are mandatory.** `Tests/Engine/` must include:
- `LassoRegression_fitsKnownFixture` — against a hand-computed ground truth.
- `CentralityRankings_matchRGroundTruth` — against `mlVAR` output on a shared CSV.
- `Bootstrap_confidenceIntervals` — stability of edges.
- `BridgeDetection_comorbidNetwork` — known bridge symptoms recovered.

Target: 6-node network on 40–100 observations estimates in **under 200 ms on iPhone 15**.

---

## 6. Repo layout (build into this)

```
thred-ios/
├── CLAUDE.md                ← this file
├── README.md                ← public
├── SECURITY.md              ← threat model
├── LICENSE                  ← AGPLv3
├── docs/
│   ├── PRD.md               ← product truth
│   ├── literature.md        ← scientific context
│   ├── design-system.md     ← visual + tone rules extracted
│   └── mocks/               ← HTML mockups + PNG exports
├── App/
│   ├── ThredApp.swift
│   ├── Onboarding/
│   ├── CheckIn/
│   ├── Journal/
│   ├── Trends/
│   ├── Network/
│   ├── Share/
│   ├── Settings/
│   └── Safety/
├── Engine/
│   ├── mlVAR/
│   ├── Centrality/
│   └── DataPrep/
├── Crypto/
│   ├── Vault.swift          ← SQLCipher key mgmt
│   └── ShareEnvelope.swift  ← AES-256-GCM + QR key
├── LLM/
│   ├── Client.swift         ← Anthropic wrapper
│   ├── Sanitiser.swift      ← on-device PII strip
│   └── Prompts/             ← one .md per use
├── Persistence/
│   ├── Models.swift         ← SwiftData entities (see PRD §6.2)
│   └── Store.swift
├── Tests/
│   ├── Engine/
│   ├── Crypto/
│   ├── Export/
│   └── Sanitiser/
└── Fixtures/
    └── demo-seed-14d.json   ← hackathon demo data
```

---

## 7. Build order (do not rearrange without asking)

From PRD §12. Ship in this order; each step should end in a running app:

**Phase 1 — Skeleton (P0)**
1. `F1` SwiftUI shell, 4-tab navigation (Today / Trends / Network / Settings)
2. `F2` Data model — `CheckIn`, `SymptomItem`, `NetworkSnapshot`, `NetworkEdge`, `ShareEvent` (exact shapes in PRD §6.2)
3. `F3` Onboarding — 5 screens, ending in first check-in
4. `F4` Daily check-in UI — 3 sliders + life-event tag + optional journal

**Phase 2 — Intelligence**
5. `F5` Claude adaptive item selection (with caching)
6. `F13` Seeded 14-day demo fixture
7. `F8` mlVAR engine in Swift (write tests first against fixtures)
8. `F9` Force-directed network view (SwiftUI Canvas)
9. `F10` Claude network interpretation

**Phase 3 — Output**
10. `F6` Journal timeline
11. `F7` Trend charts (Swift Charts)
12. `F14` Safety layer + crisis resource screen
13. `F11` PDF export + signing
14. `F12` QR share flow (client-side only for MVP)
15. `F15` Settings + full data export + nuclear-delete

**Then stop and demo.**

---

## 8. Working rules for you (Claude Code)

- **Ask before adding dependencies.** Default answer is no. If you think you need a third-party library, explain why Apple-native can't do it.
- **Write the test first** for `Engine/`, `Crypto/`, `LLM/Sanitiser.swift`. These three modules are where the product's integrity lives.
- **Commit in clinical-journal tone.** No "✨ feat: add thing 🚀". Present tense, imperative, terse: `engine: add lasso coordinate descent + BIC grid`.
- **Never silently change an architectural decision.** If you think the sequential mlVAR should become simultaneous, file the thought in `docs/decisions/` and ask.
- **If a test fails, do not delete it.** Find the bug.
- **No TODO comments without a ticket number.** Either do it or don't.
- **Run the sanitiser on every LLM call.** If you add a new Claude entry point, it goes through `LLM/Sanitiser.swift` or the PR is wrong.

---

## 9. What "done" looks like for the hackathon

- TestFlight build up
- All P0 features working on a demo iPhone
- Seeded 14-day fixture produces a network with a clear central node and a visible sleep→mood loop
- Encrypted PDF exports + decrypts in a browser given the QR
- GitHub repo public under AGPLv3 with README, SECURITY.md, screenshots
- 90-second demo video
- `thred.health` landing page live

---

## 10. Out of scope — do not start these, do not argue

- Android
- Apple Watch / HealthKit integration
- iCloud multi-device sync
- Clinician web-app backend (the decrypt-in-browser viewer is fine, a stateful backend is not)
- Therapy chatbot, AI coaching, intervention recommendations
- Gamified streaks, reminders that pressure the user, push for engagement
- Acute crisis handling beyond the documented route to 988 / 3114 + clinician
- Diagnosis assistance for the clinician

If the user asks for these, point them at `PRD.md §10` and this section.

---

## 11. One-line ethos

> Your anxiety and depression aren't a diagnosis. They're a network of symptoms feeding each other. Thrēd shows you yours, on your phone, and nobody else's servers.

Every design choice should defend that sentence.

---

## 12. Commands a future Claude will actually need

All commands assume the repo root as the working directory.

```bash
# Full test suite (Engine, Crypto, Sanitiser, Persistence, LLM, Fixtures).
swift test

# Single module:
swift test --filter ThredEngineTests
swift test --filter ThredCryptoTests
swift test --filter ThredSanitiserTests

# Single test:
swift test --filter ThredEngineTests.LassoRegressionTests/test_lassoRecoversSparseGroundTruth

# Build only (no tests):
swift build

# iOS-target compile check (confirms the SPM modules work under iOS 17
# on both arm64 and x86_64 simulator slices):
xcodebuild -scheme ThredEngine -destination 'generic/platform=iOS Simulator' build

# Regenerate the demo fixture (authoring only, commit the diff):
THRED_REGENERATE_FIXTURES=1 swift test --filter ThredFixturesTests.DemoSeedTests/test_regenerateFixture_writable
```

The iOS app shell is a separate target added in Xcode (see `docs/HANDOFF-MORNING.md`). It consumes this SPM package as a **local** dependency.

## 13. Repo state as of 2026-04-22 morning

The SPM workspace at the repo root has six library targets:

| Target | Role | Depends on |
|---|---|---|
| `ThredSanitiser` | PII strip before any LLM call | — |
| `ThredCrypto` | Keychain vault + AES-GCM share envelopes + QR payload | — |
| `ThredPersistence` | Pure Codable domain models | — |
| `ThredEngine` | mlVAR (lasso + BIC), centrality, bridges | — (Foundation only) |
| `ThredLLM` | Claude client, sanitiser pipeline, prompts | `ThredSanitiser`, `ThredPersistence` |
| `ThredFixtures` | Deterministic 14-day demo seed | `ThredPersistence` |

No SwiftData models yet — they live in the iOS app target (to be added in the morning handoff) and project from `ThredPersistence.CheckIn` et al. via a `SwiftDataMapping` file.

Full implementation plan used for the overnight build: `docs/superpowers/plans/2026-04-22-thred-foundation.md`.
Decision log: `docs/decisions/0001` … `0004`.

