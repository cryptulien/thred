# Thrēd — iOS

> Your anxiety and depression aren't a diagnosis. They're a network of symptoms feeding each other. Thrēd shows you yours, on your phone, and nobody else's servers.

An open-source iOS app that builds a person's individual psychopathology network from short daily check-ins, runs entirely on-device, and lets the user share a clinician-ready report with their psychiatrist — only when and only what they choose.

## Status
Hackathon build · Claude Opus 4.7 World Finals · April 2026

## Stack
iOS 17+ · Swift 6 / SwiftUI · SwiftData + SQLCipher · Accelerate (mlVAR) · Claude 4.7 Sonnet · CryptoKit · PDFKit · XCTest. **No third-party analytics, crash reporting, or logging.**

## Getting started
```bash
git clone github.com/thred-health/thred-ios
cd thred-ios
open Thred.xcodeproj
# set your Anthropic API key in Settings on first launch
```

## Docs
- `CLAUDE.md` — persistent instructions for Claude Code
- `docs/PRD.md` — product requirements
- `docs/literature.md` — scientific context
- `docs/design-system.md` — visual + tone rules
- `docs/mocks/` — HTML mockups (mobile, web, pitch)
- `SECURITY.md` — threat model

## License
AGPLv3. CLA required for contributors.

## Author
Julien Lelandais, MD — psychiatry resident, CHU de Caen, France.
