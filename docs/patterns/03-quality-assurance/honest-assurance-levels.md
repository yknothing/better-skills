---
name: honest-assurance-levels
chinese_name: 诚实保障分级
category: quality-assurance
sources:
  - LoopOS
description: Label every review or acceptance verdict with the lowest actually verified independence level (L0-L4), never inflating same-session roleplay to independent peer review.
also_named_as: []
status: active
---

# 诚实保障分级 · Honest Assurance Levels

> **Category**: 03. 质量保证模式
> **Sources**: LoopOS
> **Status**: active

## What this pattern is

Honest assurance levels classify the true epistemic independence of a review or acceptance decision on a monotonic five-tier ladder:

- **L0 — Self-attested**: Builder checks its own work without separation.
- **L1 — Role-separated (same session)**: Same context window adopts a reviewer persona; useful critique, still shares builder blind spots.
- **L2 — Verified fresh contexts**: Separate sub-agent or session with clean context inspecting an immutable target (commit/diff/artifact).
- **L3 — Verified distinct model families**: Independent review executed on a different model family.
- **L4 — Verified distinct providers or accountable human**: Cross-provider review or signed-off human inspection.

The rule is strictly monotonic and conservative: **always report the lowest level actually proved**. Self-declared independence inside one prompt never upgrades L1 to L2+.

## Why it works

Agents frequently simulate "multi-agent peer review" inside a single session and present the output as independent sign-off. That inflates confidence while preserving shared context bias. Requiring an explicit L0–L4 label forces transparency about what was actually isolated, so operators know when human or cross-model review is still required before shipping.

## When to use it

- Acceptance gates for autonomous or multi-cycle workflows where builder confidence cannot be trusted as proof.
- Multi-perspective or adversarial review skills that may degrade across platforms (e.g., single-session fallback when sub-agent dispatch is unavailable).
- Audit or compliance summaries where stakeholders rely on review provenance.

Skip it for casual brainstorming or low-stakes drafting where formal provenance adds unnecessary ceremony.

## Used by

- `bs-goal-loop` — Phase 4 and Phase 5 mandate an explicit L0–L4 assurance tag on every review and acceptance verdict and forbid inflating same-session review above L1.

## Examples

```markdown
## Acceptance Verdict
- Verdict: ACCEPTED_WITH_LIMITATIONS
- Assurance Level: L1 (same-session role-separated review; no fresh-context sub-agent was dispatched)
- Deterministic Gates: PASS (unit suite 42/42 on commit a1b2c3d)
- Limitation: Independent L2/L4 review required before merge.
```

## Related patterns

- [`independent-verification-pass`](../03-quality-assurance/independent-verification-pass.md) — achieves L2+ assurance by isolating the verification context from the builder
- [`confidence-anchors`](../03-quality-assurance/confidence-anchors.md) — prevents inflation of subjective judgments; honest assurance levels prevent inflation of review provenance
- [`multi-perspective-review`](../03-quality-assurance/multi-perspective-review.md) — defines specialist lenses whose true independence is graded by L0–L4
