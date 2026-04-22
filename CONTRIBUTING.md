# Contributing to Thrēd

Thanks for looking. This project runs under AGPLv3. Before merging any code we need a signed CLA on file so the project can be dual-licensed later. The CLA template is published on thred.health.

## Ground rules

- Apple-native only. No third-party analytics, crash reporters, logging SDKs, or UI frameworks. If you think a dep is necessary, open an issue labelled `deps-discussion` first. Default answer is no.
- Tests first for anything under `Sources/ThredEngine/`, `Sources/ThredCrypto/`, `Sources/ThredSanitiser/`. Every PR that touches these without tests is closed.
- Commit style: terse, imperative, lowercase scope. Example: `engine: add bridge detection for comorbid networks`. No emoji, no conventional-commits prefixes.
- Accessibility is shipped, not deferred. VoiceOver labels, Dynamic Type, no colour-only information.
- Copy the tone of `docs/design-system.md §5` for any user-facing string.

## Running tests

```bash
swift test
swift test --filter ThredEngineTests
swift test --filter ThredEngineTests.LassoRegressionTests/test_lassoRecoversSparseGroundTruth
```

## Reporting security issues

See `SECURITY.md`. Do not open public issues for vulnerabilities.
