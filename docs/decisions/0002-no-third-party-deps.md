# 0002 — No third-party Swift package dependencies

**Date**: 2026-04-22
**Status**: Accepted

**Context**: `CLAUDE.md §2` and `docs/PRD.md §6.1` prohibit third-party analytics, crash reporters, and logging SDKs. The question is whether "third-party dependencies" extends to *functional* SPM packages (e.g. a lasso library, a QR generator).

**Decision**: Yes. No third-party SPM deps in v1, regardless of whether the dep is user-visible. Every capability we need has an Apple-native answer:
- Regression: Accelerate / vDSP + handwritten coordinate descent.
- Crypto: CryptoKit, Security (Keychain), CommonCrypto.
- NER: NaturalLanguage (`NLTagger` with `.nameType`).
- QR: `CIFilter.qrCodeGenerator` from CoreImage.
- PDF: PDFKit.
- Charts: Apple Swift Charts.

**Consequences**:
- Slower to reach feature parity with some R/Python ecosystems for regression.
- Full auditability for the AGPL release — every line on-device is ours or Apple's.
- If a blocker appears, the decision is revisited via a new ADR, not silently.
