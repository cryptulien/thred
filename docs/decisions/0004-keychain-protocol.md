# 0004 — Keychain access behind a protocol, not a singleton

**Date**: 2026-04-22
**Status**: Accepted

**Context**: `swift test` runs on macOS CLI without a signed app bundle, so direct calls to `SecItemAdd` with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` cannot authenticate. We still want the `Vault` logic to be test-covered.

**Decision**: Introduce a `KeychainStore` protocol with two implementations:
- `SystemKeychainStore` — the production implementation, wrapping `SecItem*`.
- `InMemoryKeychainStore` — used exclusively in tests; lives in the product library so test doubles are first-class.

**Consequences**:
- `Vault` takes a `KeychainStore` in its init, defaulting to `SystemKeychainStore()`.
- Tests exercise every branch of `Vault` without keychain entitlements.
- A future `MockKeychainStore` can be added to reproduce device-lock failures.
