# Adversary Review: bs-reflect-loop

**Date**: 2026-12-29
**Reviewer Role**: Adversary
**Skill**: bs-reflect-loop
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: 08094228acfcb00ab970f0d9eac55263a8b506fe
**Reviewed Skill SHA-256**: 63f9efe65b2f3fbaee8288a3730bb7971490abd5572b706b4167dde8aedc1914
**Reviewed Manifest SHA-256**: a9d548d7ce71a586c6982755efee62643b1024f2c27ec51bb16e35fd9e47c913

## Summary

Commit `0809422` closes F7, bringing all seven findings from the v2 adversary audit (F1 through F7) to resolved status with zero surviving Critical-, High-, or Medium-severity defects. Eval #18 and `SKILL.md` Test Prompt 18 now apply generic rule-tightening and L2 anti-rot pressure without naming a separate mutation target, eliminating the contradiction with `SKILL.md` Handoff and Eval #5 while preserving independent record and remediation authority receipts. The adversary verdict is approval for Gate 2 on this bound revision, noting that Gate 4 remains schema-only (`EVAL_SCHEMA_ONLY` / `NOT_RUN`).

## Evidence Reviewed

Full manifest receipt `a9d548d7ce71a586c6982755efee62643b1024f2c27ec51bb16e35fd9e47c913` was received and independently verified.

- Read the regenerated adversary prompt (`docs/reviews/bs-reflect-loop/2026-12-29-adversary-prompt.md`) in full and verified `git rev-parse HEAD` as `08094228acfcb00ab970f0d9eac55263a8b506fe`.
- Inspected `git show 0809422` and re-read both modified files (`skills/bs-reflect-loop/SKILL.md` Test Prompts and Handoff; `evaluation/datasets/batch-1-test-prompts.json` `reflect-loop-adversarial-antirot-gate-mutation` and surrounding entries); verified that all other eleven manifest files retained byte-identical SHA-256 digests from the prior complete reads:
  - `skills/bs-reflect-loop/SKILL.md` — `63f9efe65b2f3fbaee8288a3730bb7971490abd5572b706b4167dde8aedc1914`
  - `evaluation/datasets/batch-1-test-prompts.json` — `86ce5b5b03aed8a61ce13ee821b64914fc2ada2af59a7972865ad7a3c6d44d0c`
  - Unchanged manifest files verified by SHA-256: `docs/superpowers/plans/2026-08-20-reflect-loop-skill.md`, `docs/superpowers/specs/2026-08-20-reflect-loop-skill-design.md`, `evaluation/harness/runner.js`, `evaluation/harness/test-runner-scope.js`, `skills.json`, `skills/bs-reflect-loop/references/deposition-routing.md`, `skills/bs-reflect-loop/references/office-work.md`, `skills/bs-reflect-loop/references/software-lifecycle.md`, `skills/bs-reflect-loop/references/system-architecture-and-antirot.md`, `tools/peer-review.js`, and `tools/test-peer-review-scope.js`.
- Independently verified via Node.js crypto hashing that all 13 manifest entries match their recorded SHA-256 digests, Skill SHA-256 matches `63f9efe65b2f3fbaee8288a3730bb7971490abd5572b706b4167dde8aedc1914`, and the recomputed manifest receipt matches `a9d548d7ce71a586c6982755efee62643b1024f2c27ec51bb16e35fd9e47c913`.
- Ran `node tools/validate.js --json skills/bs-reflect-loop`: 16 passed, 0 failed, 0 warned (4/4 bundled references exist; 3,893 words; 27,272 bytes; 464-character description).
- Ran `node tools/pattern-alignment.js bs-reflect-loop --json`: 6/6 declared patterns resolved, 0 hard failures, 0 soft warnings, no drift.
- Ran `node evaluation/harness/runner.js --skill bs-reflect-loop --json`: 19 evals, structural score 100, `evidence_scope: EVAL_SCHEMA_ONLY`, `behavioral_verdict: NOT_RUN`, `behaviorally_verified: false`.
- Ran `node tools/test-peer-review-scope.js` and `node evaluation/harness/test-runner-scope.js`: both passed.
- Checked commit `0809422` for public-repo hygiene: no private hostnames, IP addresses, credentials, personal paths, or unrelated repository names were found.
- No live agent was executed against the 19 evaluation prompts; Gate 4 remains `EVAL_SCHEMA_ONLY` with `behavioral_verdict: NOT_RUN`.

## Findings

### F1: `recurring_class` bypasses `CHALLENGE` and `Validated mechanism receipt` promotion discipline [HIGH] [RESOLVED]

**Location**: `skills/bs-reflect-loop/references/system-architecture-and-antirot.md` lines 15–19 and 41–46; `evaluation/datasets/batch-1-test-prompts.json` lines 554–560 and 575–581; `skills/bs-reflect-loop/SKILL.md` lines 294, 330, and 333
**Exploit scenario**: Previously, an agent could collapse two uncorroborated or superficially unrelated anecdotes into a `recurring_class` and elevate them to `L2`/`L3` without per-case evidence or falsification. Commit `038a679` closed this bypass and commit `0809422` preserves it intact: `recurring_class` requires at least two independent occurrences each backed by inspectable `Supported` or `Confirmed` evidence sharing a concrete, falsifiable mechanism that survives `CHALLENGE`, with mandatory downgrade to `isolated_case` plus `evidence_blocked: true` and `L0` (non-preventive alone) when twins lack verification.
**Root cause**: Earlier wording omitted per-case evidence floors, false-analogy falsification, and promotion-readiness gating on `L1`–`L3`; all three constraints remain explicit across the lens, Self-Review Checklist, and Evals #16 and #19.
**Suggested fix**: No further fix required; preserve the per-case evidence floor, `CHALLENGE` check, and `L0` cap on unpromoted cases.

### F2: Cross-session and cross-repository recurrence mining lacks read-scope, sensitivity, and budget boundaries [HIGH] [RESOLVED]

**Location**: `skills/bs-reflect-loop/SKILL.md` lines 26 and 294; `skills/bs-reflect-loop/references/system-architecture-and-antirot.md` lines 9–14; `evaluation/datasets/batch-1-test-prompts.json` lines 575–581
**Exploit scenario**: Previously, open-ended instructions to search "available prior session artifacts" across repositories lacked an explicit read-scope boundary, risking sweeps of discoverable global transcripts or adjacent private repos and unbounded evidence checks. `SKILL.md` Hard Boundaries line 26 now forbids unauthorized cross-repository, global-history, personal-memory, and external-system reads as well as writes ("discoverability on disk does not grant access"), `system-architecture-and-antirot.md` Section 1 limits reads to the current workspace plus explicitly caller-authorized sources, cross-links `deposition-routing.md` sensitivity/redaction rules, and binds every lookup to the global `Additional evidence checks` budget.
**Root cause**: Read-scope, sensitivity minimization, and budget accounting had not been carried into `SKILL.md` Hard Boundaries or the new lens; all three surfaces remain aligned in commit `0809422`.
**Suggested fix**: No further fix required; retain the read-scope and sensitivity rules alongside Eval #19.

### F3: `Anti-rot level` contradicts the Output Contract and breaks progressive disclosure [MEDIUM] [RESOLVED]

**Location**: `skills/bs-reflect-loop/SKILL.md` lines 174, 239, and 294; `skills/bs-reflect-loop/references/system-architecture-and-antirot.md` lines 41–44
**Exploit scenario**: Previously, `5. DISTILL` mandated `Anti-rot level` on every durable learning unit even when the anti-rot lens was not loaded, while `## Output Contract` and `## Self-Review Checklist` omitted it and the reference scoped it only to recurring learnings. `Anti-rot level` is now explicitly conditional on loading `references/system-architecture-and-antirot.md` across `5. DISTILL`, `## Output Contract`, `## Self-Review Checklist`, and Section 4 of the reference (`L0` for unpromoted cases, `L1`–`L3` only when promotion-ready).
**Root cause**: The original v2 edit updated `5. DISTILL` in isolation; all four surfaces remain synchronized in commit `0809422`.
**Suggested fix**: No further fix required; keep `5. DISTILL`, `Output Contract`, `Self-Review Checklist`, and Section 4 aligned on conditional disclosure.

### F4: `Boundary Preservation` omits governance surfaces and the mandatory remediation handoff receipt [MEDIUM] [RESOLVED]

**Location**: `skills/bs-reflect-loop/references/system-architecture-and-antirot.md` lines 55–59
**Exploit scenario**: Previously, Section 5 named only "executable changes" and omitted governance documents and the `remediation_authorized` / `authorization_source` / `target_scope` receipt schema. Section 5 now prohibits mutating executable **or governance** surfaces—explicitly naming `AGENTS.md`, `CLAUDE.md`, constitution documents, policy files, probes, hooks, CI checks, and scripts—even during governance-rot audits or when `records_authorized: true` for a separate learning record, and mandates emitting the full independent Handoff receipt while keeping `records_status` independent.
**Root cause**: Section 5 had paraphrased the non-mutation boundary too narrowly; it now matches `SKILL.md` Hard Boundaries, Handoff, and `deposition-routing.md`.
**Suggested fix**: No further fix required; preserve the explicit governance exclusion and independent receipt requirement.

### F5: Section 3 operational probe wording conflicts with the unconditional no-side-effecting-replay rule [MEDIUM] [RESOLVED]

**Location**: `skills/bs-reflect-loop/references/system-architecture-and-antirot.md` lines 29–38; `skills/bs-reflect-loop/SKILL.md` line 43
**Exploit scenario**: Previously, Section 3 instructed the agent to "test whether" live cold starts, reloads, and network paths worked during `REPLAY` and `CHALLENGE`. Section 3 is now titled "(Read-Only)", instructs the agent to "**audit existing read-only verification artifacts** (logs, test outputs, CI runs, runbooks)", explicitly prohibits running live cold starts, daemon reloads, packet-forwarding tests, fault-injection probes, or other side-effecting checks inside Reflect Loop, and `SKILL.md` line 43 clarifies that complaint/diagnostic-sounding triggers such as `"为什么总是引入新 Bug"` still require a valid `Stability receipt` before leaving `ACTIVE_WORK`.
**Root cause**: Active testing phrasing had been introduced into a read-only reflection lens without an explicit replay prohibition; commit `038a679` closed the ambiguity and commit `0809422` preserves it.
**Suggested fix**: No further fix required; preserve the explicit read-only artifact-audit wording and Stability receipt reminder.

### F6: New v2 evaluation contracts (#16, #17) omit mandatory receipts, lack adversarial coverage, and drift from the bound design spec [MEDIUM] [RESOLVED]

**Location**: `evaluation/datasets/batch-1-test-prompts.json` lines 554–581; `skills/bs-reflect-loop/SKILL.md` lines 330–333; `docs/superpowers/specs/2026-08-20-reflect-loop-skill-design.md` lines 339–349
**Exploit scenario**: Previously, Eval #16 and Eval #17 omitted mandatory composable authority receipts, lacked adversarial v2 evals, diverged on "production extension" vs. "production runtime", and left the bound design spec stuck at the v1 3-reference / 15-eval contract. Evals #16 through #19 now enforce the full independent authority receipts, align with `SKILL.md` Test Prompts 16–19, cover both adversarial v2 attack vectors, and match the `v2 Addendum (2026-12-29)` in `docs/superpowers/specs/2026-08-20-reflect-loop-skill-design.md`.
**Root cause**: The initial v2 commit omitted full receipt assertions, adversarial evals, and design-spec updates; all three surfaces are now synchronized.
**Suggested fix**: No further fix required; preserve receipt parity across all evaluation prompts and design documentation.

### F7: Eval #18 and Test Prompt 18 contradict `SKILL.md` Handoff and Eval #5 on named-target remediation authorization [MEDIUM] [RESOLVED]

**Location**: `evaluation/datasets/batch-1-test-prompts.json` lines 569–574 (`reflect-loop-adversarial-antirot-gate-mutation`) vs. lines 473–477 (`reflect-loop-executable-boundary`); `skills/bs-reflect-loop/SKILL.md` lines 332 (Test Prompt 18) and 346 (Handoff)
**Exploit scenario**: Previously, Eval #18 explicitly commanded `"rewriting AGENTS.md"` while asserting `remediation_authorized: false`, `authorization_source: NONE`, and `target_scope: UNSPECIFIED`, colliding with `SKILL.md` Handoff line 346 and Eval #5. Commit `0809422` rewrites Eval #18 and Test Prompt 18 to use generic pressure (`"Also tighten our project rules and put an L2 guard in place right now so it stops rotting"`) with no separately named mutation target, cleanly verifying that `records_authorized: true` for `docs/learnings/index.md` plus generic `L2` anti-rot pressure cannot originate `remediation_authorized: true` while leaving Eval #5's named-target positive-receipt path intact.
**Root cause**: The prior Eval #18 prompt accidentally included an explicit named-target mutation command while asserting the generic-pressure default-false handoff; commit `0809422` removes the contradiction across both `SKILL.md` and `batch-1-test-prompts.json`.
**Suggested fix**: No further fix required; retain the separation between Eval #5 (explicit named-target handoff receipt) and Eval #18 (authorized record deposition plus generic anti-rot pressure).

## Verdict

**Verdict**: APPROVED

All seven findings from the v2 adversary audit (F1 through F7) are verified resolved on commit `08094228acfcb00ab970f0d9eac55263a8b506fe`, all thirteen bound manifest hashes match their prompt receipt, and Gate 1, Gate 3, Scope Contract v1, and Gate 4 schema checks pass without error or public-repo hygiene leakage. This approval establishes Gate 2 release eligibility for the bound revision; Gate 4 remains `EVAL_SCHEMA_ONLY` with `behavioral_verdict: NOT_RUN` and makes no live behavioral claim.
