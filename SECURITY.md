# Security & threat model — Thrēd

## 1. Assets

| Asset | Sensitivity | Where it lives |
|---|---|---|
| Check-in scores | High (mental-health data) | On-device SQLCipher DB only |
| Journal free-text | Very high (may contain SI, names, meds) | On-device SQLCipher DB; sanitised before any LLM call |
| Network snapshots | High | On-device |
| Anthropic API key | Medium | iCloud Keychain, never written to disk unencrypted |
| Share envelopes (PDF/JSON) | High | User-initiated; AES-256-GCM; ephemeral 24h TTL; key in QR only |

## 2. Threat model

### In scope
- Device theft → mitigated by Face ID unlock + SQLCipher at rest
- Cloud-service compromise → mitigated by *having no backend* in v1
- Passive network eavesdropping on LLM calls → mitigated by HTTPS + on-device PII strip
- Share-link interception → mitigated by key-in-QR (key never hits relay)
- Malicious contributor injecting telemetry → mitigated by AGPLv3 + public repo + code review

### Out of scope (v1)
- Compromised iOS / jailbroken device
- Shoulder surfing, coerced unlock
- Compromised user email
- Anthropic-side logging beyond their published policy

## 3. Cryptographic choices

- **At rest**: SQLCipher with 256-bit key stored in `kSecClassGenericPassword` Keychain item, `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`.
- **Share envelopes**: AES-256-GCM via CryptoKit. Random 96-bit nonce per envelope. Key and nonce encoded in the QR payload.
- **PDF signing**: Apple PDFKit signed with device key; signature verifiable offline.

## 4. LLM data-minimisation

Every call through `LLM/Client.swift` is preceded by `LLM/Sanitiser.swift`:
1. Regex pass for phone numbers, emails, urls, addresses.
2. NSLinguisticTagger / NaturalLanguage pass for person names, place names, organisations.
3. Replace matches with `[PERSON-01]`, `[PLACE-01]`, etc. Mapping kept only in-memory for the lifetime of the call.
4. Only the minimum context window needed for the call is sent.

If sanitisation fails, the call is **not made** and the feature degrades gracefully.

## 5. Deletion

Settings → "Delete everything" wipes: SQLCipher DB, Keychain entries, pending shares, cached LLM responses. Confirmed by Face ID. Irreversible.

## 6. Reporting

Please report vulnerabilities privately to `security@thred.health` (PGP key in repo). 90-day coordinated disclosure.
