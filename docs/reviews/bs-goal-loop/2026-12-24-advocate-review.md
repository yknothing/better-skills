# Advocate Review: bs-goal-loop

**Date**: 2026-12-24
**Reviewer Role**: Advocate
**Skill**: bs-goal-loop
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: 2d6743d7ddc19eeda7c80d0c58bb468f1bfacb2d
**Reviewed Skill SHA-256**: 313d0017dc8178dadcb22ae5f16158a676f7b8657adfd6da69fbaf2f0663eded
**Reviewed Manifest SHA-256**: 40a968035f79a9d156df66ff9662b954fedb1c1949c50c738bf3b420fba49369

## Executive Summary

I would ship this revision as guidance for supervised agent workflows. It gives the operator a way to distinguish a promising cycle from an accepted outcome and tells the agent exactly when to stop after an interrupted external action. The checks below establish document and evaluation contract consistency. Live agent behavior remains unverified.

## Evidence Reviewed

Full manifest receipt `40a968035f79a9d156df66ff9662b954fedb1c1949c50c738bf3b420fba49369` was received and independently verified.

- I ran `git rev-parse HEAD` and used Python to compare all nine files byte for byte with `git show` at the recorded revision. I recomputed each SHA-256 and the digest of the ordered manifest. The prompt contains the exact skill body.
- I loaded `skills/bs-goal-loop/SKILL.md` through its path in `skills.json` and checked the seven declared patterns, deep tier and direct legacy alias. I read `skills/bs-goal-loop/references/contract-templates.md` and `skills/bs-goal-loop/references/recovery-and-false-completion.md` against the six phases.
- I parsed `evaluation/datasets/batch-1-test-prompts.json` and traced all four goal-loop cases through the instructions. The overnight request needs measurable limits, the rename takes one pass, a failed integration test vetoes the vote, and the uncertain webhook stops recovery before replay.
- I reviewed `evaluation/harness/runner.js` and `evaluation/harness/test-runner-scope.js`. Running `node evaluation/harness/runner.js --skill bs-goal-loop --json` reported four cases, structural score 100, `EVAL_SCHEMA_ONLY` and `NOT_RUN`. Running `node evaluation/harness/test-runner-scope.js` passed, including the fixture with meaningless expected behavior.
- I reviewed `tools/peer-review.js` and `tools/test-peer-review-scope.js`. In memory, I regenerated the advocate scope and compared it with the supplied prompt. They matched. The disposition checker accepted a single PASS and rejected both NEEDS_POLISH and contradictory fields.
- `bash tools/validate.sh skills/bs-goal-loop/` passed 16 checks including both resources. `node tools/pattern-alignment.js --strict` resolved all seven patterns and found each in the body. `bash tools/check-patterns.sh` reported zero ghost references and zero orphan active patterns.

## Dimension Scores

| Dimension | Score | Key Strength | Key Concern |
|-----------|------:|--------------|-------------|
| Clarity of trigger description | 9/10 | Excludes straightforward edits and points to the implementation workflow. | The long description packs several conditions into one sentence. |
| Hard rules / safety gates | 9/10 | Even a unanimous vote cannot override a failed invariant. | The host must enforce the actual permissions. |
| Workflow correctness | 9/10 | The frozen cycle ledger and separate verdict preserve who observed what. | Restoring the runtime requires details beyond the example ledger. |
| Pattern application | 9/10 | The frozen contract and explicit exit states guide concrete decisions. | Name matching alone cannot verify how agents apply them. |
| Test prompt coverage | 8/10 | The recovery case exercises a costly duplicate-action risk. | No case covers a changed runtime with an unchanged target. |
| Bundled resources | 8/10 | The recovery matrix distinguishes five kinds of prior effects. | The ledger lacks a dedicated runtime field. |
| Maintainability | 8/10 | Two short references keep the core workflow readable. | The exit vocabulary appears in multiple templates. |
| Production readiness | 8/10 | Suitable for operator-supervised use with visible approval boundaries. | The harness provides no evidence of unattended execution quality. |

## Strongest Aspect

The recovery rule separates evidence that a request was attempted from evidence that its effect occurred. In the billing example a crash after dispatch leaves both success and failure possible. The operator gets a decision they can act on because the agent must reconcile authoritative state, preserve the remaining budget and stop if the effect is still uncertain. A second dispatch cannot serve as the diagnostic.

## One Improvement

Add a runtime identifier to the Phase 3 ledger template alongside the base revision. Phase 6 requires a fork when the runtime changes. A recorded runtime version or environment digest would let a new reviewer make that decision even when the source commit stayed identical.

## Verdict

**Verdict**: PASS

The design gives a reviewer concrete reasons to reject false completion, including stale evidence and missing authority. The ledger improvement is optional because Phase 3 already requires recording the environment. This is an AI design review with no human sign-off, behavioral certification or authorization for external actions.
