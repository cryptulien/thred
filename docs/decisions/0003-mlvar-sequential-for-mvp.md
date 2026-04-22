# 0003 — mlVAR fitted sequentially for MVP

**Date**: 2026-04-22
**Status**: Accepted

**Context**: `mlVAR` (Epskamp) fits temporal and contemporaneous networks simultaneously via multilevel estimation. For a single-subject MVP with 14–40 observations, simultaneous estimation is overkill and slow.

**Decision**: Fit temporal VAR-1 first via lasso CD. Then compute residuals. Then compute contemporaneous partial correlations by inverting the residual covariance (GGM). This matches the staged approach used in `graphicalVAR` and is the MVP per PRD §11.1.

**Consequences**:
- 6-node estimation on 40–100 observations completes well under 200 ms on an iPhone 15 (target per PRD §6.3).
- We lose coverage of within-subject × between-subject variance decomposition, which does not apply to single-subject use anyway.
- Post-v1, we can swap in a simultaneous estimator without changing the `MLVar.estimate(...)` signature.
