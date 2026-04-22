# 0001 — Multi-target Swift Package at repo root

**Date**: 2026-04-22
**Status**: Accepted

**Context**: We need the engine, crypto, and sanitiser modules to be testable from CLI and consumable by the iOS app target. We also need them to be auditable on their own for the AGPL story.

**Decision**: Keep a single `Package.swift` at the repo root with one product per concern. The iOS app (added in Xcode in the morning handoff) consumes this package as a **local** SPM dependency (File → Add Package Dependencies → Add Local → select repo root).

**Consequences**:
- `swift test` runs the full non-UI test suite in CI without Xcode.
- No Xcode project is required to review, test, or ship the integrity-critical code.
- The iOS target imports e.g. `import ThredEngine`, keeping UI code out of the tested surface.
- SwiftData models live in the iOS target, not in `ThredPersistence`. `ThredPersistence` owns the pure Codable shapes; the iOS target projects those into SwiftData `@Model` classes at the app layer.
