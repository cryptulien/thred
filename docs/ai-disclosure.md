# AI disclosure and high-risk use case framework

> Source of truth for how Thrēd handles its regulatory position as a **High-Risk Use Case** under the Anthropic Usage Policy. Changes to any of the guarantees below require updating this document, the in-app onboarding disclosure, and any PDF / network-interpretation caption that references it.

## Regulatory position

Thrēd processes self-reported mental-health data and uses Claude (via the Anthropic API) to produce:

- Adaptive item selection for daily check-ins
- Plain-language interpretation of the estimated psychopathology network
- A pre-consultation clinical summary for a psychiatrist
- Severity triage of journal entries that trip an on-device safety pre-filter
- Structured entity extraction from free-text journal entries

Under Anthropic's **Usage Policy** (`anthropic.com/legal/aup`), this places Thrēd squarely within the **High-Risk Use Case** category covering "healthcare decisions, medical diagnosis, patient care, therapy, mental health, or other medical guidance".

## The two mandatory safeguards — how Thrēd satisfies each

### 1. Qualified-professional human review

> "A qualified professional in that field must review the content or decision prior to dissemination or finalization."

- Thrēd never acts autonomously on Claude output.
- Every clinician-facing artefact — the pre-consult PDF, the network interpretation, the safety-severity classification — is **read by the patient's psychiatrist** (or equivalent qualified clinician) before any clinical decision is made.
- The product surface repeatedly frames the app as *a tool for conversation with your clinician*, never as a substitute.
- The safety flow never makes treatment decisions: it surfaces crisis resources (988, 3114, Samaritans, findahelpline.com) and leaves escalation to the user and their clinician.

### 2. AI disclosure to the user

> "You must disclose to them that you are using AI to help produce your advice, decisions, or recommendations. This disclosure must be provided at a minimum at the beginning of each session."

- The onboarding flow carries a dedicated screen titled "Claude helps here" explaining which product layers use AI (five specifically named: adaptive item selection, network interpretation, clinician summary, safety triage, journal entity extraction), and stating that the output is clinician-reviewed.
- Settings → "Claude API key" lists the same five usages, and the app works fully without a key (deterministic on-device fallbacks).
- Every Claude-generated surface carries a visible caption: **"Generated with Claude · Review with your clinician"** — on the Network interpretation, inside the PDF footer, and on any future AI-surfaced text.
- The disclaimer is stored in user-visible strings — never swallowed.

## Data handling guarantees

- **No model training on user data.** Anthropic Commercial Terms: *"Anthropic may not train models on Customer Content from Services."*
- **No long-term retention.** Anthropic's default retention for Customer Content is subject to their Data Processing Addendum. We neither rely on nor extend retention beyond that baseline. All user data is stored on-device only.
- **PII stripped before any API call.** `SanitisedClaudeClient` forces `Sanitiser` on every request. Emails, phone numbers, URLs, persons, places, and organisations are replaced with stable placeholders before leaving the device. See `docs/SECURITY.md §4`.
- **No backend.** Thrēd has no server. The only network call made by the app is to `api.anthropic.com`, and only after the sanitisation step above.

## What Thrēd will not do — ever

- Diagnose, suggest a diagnosis, or describe the user with diagnosis language.
- Recommend medication, dosage, or therapy technique.
- Take an autonomous action based on Claude output — every clinician-facing artefact is user-initiated.
- Send raw journal text (unsanitised) to any third-party service.
- Train, fine-tune, or persist user data server-side.
- Re-sell or re-share user data in any form.

## Suicidal-ideation handling (explicit)

Anthropic's Usage Policy prohibits content that would "facilitate, promote, or glamorize any form of suicide or self-harm". Thrēd does the opposite:

1. On-device regex pre-filter (`SafetyPreFilter`) scans every saved journal entry. 18 curated bilingual phrase patterns.
2. Positive hit → **immediately** presents the `CrisisResourceView` with 988 (US), 3114 (FR), Samaritans (UK), findahelpline.com (international). This is never deferred to Claude.
3. In parallel, the sanitised text is sent to Claude's `SafetyClassifier` prompt for severity triage (`none`, `passive`, `active_no_plan`, `active_with_plan`, `active_with_intent`).
4. The classification result is never surfaced to the user as a label. Its only downstream use is to shape what the clinician sees in the next pre-consult report and, in future versions, to trigger an urgent-share flow.

The pre-filter trips regardless of Claude availability. Claude enhances triage; it never gates the safety response.

## Reviewers

This document is reviewed before any user-facing change to the Claude integration surface. Reviewers:

- Julien Lelandais, MD — psychiatry resident, project author, Thrēd.
- Future reviewers: Thrēd Clinical Advisory Board (to be formed post-v1).

## Changelog

- **2026-04-22** — first version. Codifies the human-in-the-loop, AI disclosure, and PII-sanitisation posture as the app ships Phase 3B + 3C + 3D.
