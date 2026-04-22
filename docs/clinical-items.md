# Clinical item catalogue — Thrēd EMA

> Canonical reference for every item Thrēd presents to the patient. If a slider exists in the app, its full wording, anchors, recall window, and validation pedigree lives here. If you change an item, change it here first, then in `Sources/ThredPersistence/ItemCatalog.swift`, then run the tests.

## Design principles (why this catalogue looks this way)

- **Short but non-degenerate recall window.** EMA items classically ask "right now" — but Thrēd's cadence is **one check-in per day** at a user-chosen anchor time (default 20:00). Recall window is `"since your last check-in"`, i.e. roughly 24 hours. Items that don't travel well over that window (e.g. "right this moment") have been rephrased.
- **No diagnosis language in the patient-facing text.** The app never says "depression symptom". It asks about the experience. `depressed` the item is spelled `Feeling down, depressed, or hopeless` because that is PHQ-9 verbatim; the user sees the question, not the taxonomy.
- **Direction declared, not inferred.** Every item carries a `direction`: whether a higher slider value means a worse state (e.g. anxiety) or a better one (e.g. mood). `mlVAR` uses this to build interpretable partial correlations.
- **Clinical sources cited.** Each item is either verbatim from PHQ-9 / GAD-7, rephrased from those scales to suit EMA pacing, or drawn from the published EMA literature (Myin-Germeys, Wichers, Nolen-Hoeksema). If I had to invent phrasing, I flag it as `custom`.
- **Bipolar scale convention: 0 = worst, 10 = best for `higherBetter` items; 0 = absent, 10 = nearly all-day / severe for `higherWorse` items.** This is the opposite of PHQ-9/GAD-7 scoring by convention, but it produces intuitive sliders once the anchor labels are read. The `direction` field makes the interpretation unambiguous downstream.

## The 16 items

### Core affect — always available

| Code | Prompt text (patient-facing) | Low anchor | High anchor | Direction | Source |
|---|---|---|---|---|---|
| `mood` | Overall mood since your last check-in | very low | very good | higherBetter | custom / aligns with Wichers et al. 2015 |
| `anhedonia` | Interest or pleasure in your usual activities | absent | as usual | higherBetter | PHQ-9 #1, rephrased for EMA |
| `depressed` | Feeling down, depressed, or hopeless | not at all | nearly all day | higherWorse | PHQ-9 #2 |

### Anxiety cluster — from GAD-7, adjusted to EMA pacing

| Code | Prompt text | Low anchor | High anchor | Direction | Source |
|---|---|---|---|---|---|
| `anxiety` | Feeling nervous or on edge | not at all | nearly all day | higherWorse | GAD-7 #1 |
| `worry` | Unable to stop or control worrying | not at all | nearly all day | higherWorse | GAD-7 #2 |
| `restless` | Restless, hard to sit still | not at all | nearly all day | higherWorse | GAD-7 #5 |

### Sleep

| Code | Prompt text | Low anchor | High anchor | Direction | Source |
|---|---|---|---|---|---|
| `sleep` | Quality of last night's sleep | poor | restorative | higherBetter | custom / Pittsburgh-inspired |
| `sleep_onset` | Time it took you to fall asleep | within fifteen minutes | over an hour | higherWorse | custom |

### Cognitive

| Code | Prompt text | Low anchor | High anchor | Direction | Source |
|---|---|---|---|---|---|
| `rumination` | How much you've been stuck on negative thoughts | not at all | constantly | higherWorse | Nolen-Hoeksema 1991 (rephrased) |
| `concentration` | How able you felt to concentrate | not at all | fully | higherBetter | PHQ-9 #7, inverted |

### Somatic / energy

| Code | Prompt text | Low anchor | High anchor | Direction | Source |
|---|---|---|---|---|---|
| `energy` | Your physical energy | exhausted | vigorous | higherBetter | PHQ-9 #4, inverted |
| `somatic_tension` | Muscle tension or physical restlessness | none | severe | higherWorse | GAD-7 somatic facet |
| `appetite` | Your appetite | absent | as usual | higherBetter | PHQ-9 #5, unipolar (low-appetite signal only for MVP) |

### Interpersonal / meaning

| Code | Prompt text | Low anchor | High anchor | Direction | Source |
|---|---|---|---|---|---|
| `social` | How connected you felt to the people in your life | isolated | connected | higherBetter | Myin-Germeys et al. (social domain) |
| `self_worth` | Your sense of self-worth | feeling like a failure | feeling capable | higherBetter | PHQ-9 #6, rephrased positively |
| `irritability` | How easily you were annoyed or angered | not at all | nearly all day | higherWorse | ICD-11 mood facet |

## Item-selection strategy (the Claude loop)

- Each check-in presents **7 items** drawn from the catalogue. Never all 16. Never fewer than 5.
- `mood` and `sleep` are **always** included — they are the central-node hypothesis and the strongest lag-1 driver.
- Of the remaining 5 slots, Claude (via `AdaptiveItemSelector`) picks based on:
  1. **Trajectory relevance** — items whose last 3 values spanned > 2 points are re-asked; items that have plateaued can rotate out.
  2. **Coverage** — over a rolling 2-week window, every item in the catalogue should have been asked at least once.
  3. **Cluster balance** — at least one item each from `{core affect, anxiety cluster, sleep, somatic, social}` per check-in, to keep the network estimable.
- Falls back to a deterministic rotation when offline or when Claude's response is invalid.

## Post-v1 considerations (do not implement in MVP)

- `sleep_onset` could become a minute-precision input rather than a 0–10 slider. MVP keeps the slider for UI consistency.
- Bipolar appetite (both "poor appetite" and "overeating") requires either two items or a bipolar slider with midpoint. Both add friction; skipped for v1.
- Trauma-specific items (PCL-5 facets) are explicitly out of scope per PRD §3 (not for acute/complex trauma).

## Changelog

- **2026-04-22** — initial catalogue of 16 items. Cadence = 1 check-in/day with 7 items presented per check-in (see ADR 0005). MVP `TodayView` asks a fixed seven-item set; adaptive selection via Claude lands in Phase 3B.
