# 0005 — Cadence and item-depth pivot

**Date**: 2026-04-22
**Status**: Accepted
**Supersedes (partial)**: PRD §4.1 "default 3 prompts/day", §4.2 sampling cadence

## Context

The original PRD specified three check-ins per day, three sliders each. After a morning of running the app and reviewing the clinical literature, Julien (psychiatry resident, project author) decided:

1. Three prompts per day over-solicits the patient. Evidence from Torous / Linardon meta-analyses is that EMA attrition > 90% at 30 days in most mental-health apps, and over-prompting is a load-bearing cause.
2. Three 0–10 sliders per check-in under-measures the clinical state. There is no validated inference you can draw from "mood 6 / sleep 4 / rumination 7" alone.

## Decision

- **Cadence**: one check-in per day, at a user-chosen anchor time (default 20:00, fin de journée).
- **Depth**: each check-in presents **seven items** drawn from a 16-item clinically-grounded catalogue (`docs/clinical-items.md`): mood, sleep, anxiety, rumination, energy, concentration, self-worth. Phase 3B will let Claude rotate the optional five based on the patient's trajectory; the MVP uses a fixed seven-item deterministic selection.
- **Each item** carries its full patient-facing prompt plus 0-anchor and 10-anchor labels. No more bare-slider "Mood 0–10". The phrasing is either verbatim PHQ-9 / GAD-7 or documented rephrasing for EMA pacing.
- **Demo seed**: 28 days × 1 check-in/day (= 28 observations). Four weeks of EMA is the clinical-literature norm (Myin-Germeys, Wichers) and gives mlVAR enough observations for a stable 6-node contemporaneous network.

## Consequences

- **Onboarding step 2** goes from three time pickers to one. Copy: "One quiet prompt, once a day. Under two minutes."
- **TodayView** is a scrolling form of seven clinical-slider rows, each showing prompt + value + low/high anchor labels + slider. Higher-is-worse items use a coral accent; higher-is-better use indigo.
- **Network view** still uses the live-from-first-check-in design (Pearson-shrinkage fallback until n ≥ 10, then `MLVar.estimate`). The 10-observation threshold is now reached on day 10 of real use.
- **The jury-demo story** lengthens from "14 days" to "4 weeks". Mitigation: the "Load 28-day demo seed" button in Settings makes the reveal instant, exactly like before. The pitch line becomes: *"In four weeks, your personal network appears — or load the demo seed if you're impatient."*
- **mlVAR signal-to-noise improves** at n=28 vs n=14 (6-node network becomes estimable with smaller confidence intervals; test `test_seedProducesMoodHubInNetwork` passes deterministically).

## What this does NOT change

- The "no third-party analytics, no backend, on-device-only" position (ADR 0002).
- The Claude integration layer (five prompts, sanitised client, mandatory PII strip).
- The AGPLv3 open-source posture.
- The design-system tokens and the clinical-calm tone.
- The mlVAR estimator itself (still lasso-CD + BIC, sequential — ADR 0003).

## Open questions deferred to Phase 3B

- Should Claude's `AdaptiveItemSelector` be allowed to swap in items the user hasn't seen in a week, to force coverage? (PRD says yes, with ≥ 3 cluster coverage per check-in.)
- When should we warn a user who skips > 3 days in a row? (Not a streak; a gentle "we haven't heard from you — want to pause?".)
- Weekly "depth" assessment (full PHQ-9 + GAD-7) on top of the daily check-in — worth exploring post-v1.
