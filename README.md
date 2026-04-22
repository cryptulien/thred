# Thrēd — iOS

> Your anxiety and depression aren't a diagnosis. They're a network of symptoms feeding each other. Thrēd shows you yours, on your phone, and nobody else's servers.

An open-source iOS app that builds a person's individual psychopathology network from short daily check-ins, runs entirely on-device, and lets the user share a clinician-ready report with their psychiatrist — only when and only what they choose.

## Status
Hackathon build · Claude Opus 4.7 World Finals · April 2026

## Stack
iOS 17+ · Swift 6 / SwiftUI · SwiftData + SQLCipher · Accelerate (mlVAR) · Claude 4.7 Sonnet · CryptoKit · PDFKit · XCTest. **No third-party analytics, crash reporting, or logging.**

## Getting started

Requires Xcode 15+ and Swift 6.

```bash
git clone github.com/thred-health/thred-ios
cd thred-ios
swift test              # runs the non-UI test suite (Engine, Crypto, Sanitiser, …)
open Thred.xcodeproj    # iOS app shell; consumes the SPM modules as a local dep
# set your Anthropic API key in Settings on first launch
```

## Project layout

- `Sources/ThredSanitiser/` — PII strip before any LLM call.
- `Sources/ThredCrypto/` — Keychain vault + AES-GCM share envelopes + QR payload.
- `Sources/ThredPersistence/` — pure Codable domain models.
- `Sources/ThredEngine/` — mlVAR (lasso + BIC), centrality, bridges.
- `Sources/ThredLLM/` — Claude client, sanitiser pipeline, five prompt files.
- `Sources/ThredFixtures/` — deterministic 14-day demo seed.
- `Tests/` — one test bundle per module.

## Docs
- `CLAUDE.md` — persistent instructions for Claude Code
- `docs/PRD.md` — product requirements
- `docs/literature.md` — scientific context
- `docs/design-system.md` — visual + tone rules
- `docs/mocks/` — HTML mockups (mobile, web, pitch)
- `docs/HANDOFF-MORNING.md` — current iOS-shell handoff
- `docs/decisions/` — architecture decision records
- `docs/superpowers/plans/` — implementation plans
- `SECURITY.md` — threat model

## License
AGPLv3. CLA required for contributors.

## Author
Julien Lelandais, MD — psychiatry resident, CHU de Caen, France.
