# Advocate Review: bs-typography

**Date**: 2026-12-31
**Reviewer Role**: Advocate
**Skill**: bs-typography
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: ba5c4f9511cdb71c46ea4f330ebfed6d625d3f95
**Reviewed Skill SHA-256**: 4d9ceb0dfdd030c8b8dc6f4e388c1bc10f03f9aad5f05a6f2785ea021d31ff75
**Reviewed Manifest SHA-256**: 95094c4cb1954839355710537eaf11dbb49b4db569d328b1a920b2e97a87fce5

## Executive Summary

The strongest design choices are class-first defaults, eight hard rules before the workflow, and a blocking Step 5 gate that reports PASS, FAIL, N/A, or UNVERIFIED with evidence. The two references keep CJK punctuation and font-swap detail out of the main file until the text needs them, and the five eval prompts cover DENSE UI cleanup, mixed Chinese, loading traps, the DISPLAY versus DENSE UI Inter boundary, and specimen-trap refusal. I would ship this skill: Gate 1 passed 16/16, the declared patterns resolve, and the four last open items now match the skill, the handoff, and the eval oracle.

## Evidence Reviewed

Full manifest receipt `95094c4cb1954839355710537eaf11dbb49b4db569d328b1a920b2e97a87fce5` was received and independently verified.

Files examined:

- skills/bs-typography/SKILL.md, SHA-256 4d9ceb0dfdd030c8b8dc6f4e388c1bc10f03f9aad5f05a6f2785ea021d31ff75
- skills/bs-typography/references/cjk-mixed.md, SHA-256 116ce563cdfddb6e0cf79c598ea935abc15a7fd8215b632632190da81732557e
- skills/bs-typography/references/fonts-and-loading.md, SHA-256 c6aaed985ddcba0ca1ba529d6394bc206613d5bc863fa0fb7adfaa0a4bccd6b0
- evaluation/datasets/batch-1-test-prompts.json, SHA-256 a0cc609b50c39b4e5932b5a5a8a296959853d5758e1c42d87c31fa68ab55b83d; evals typo-happy, typo-edge, typo-loading, typo-boundary, typo-adversarial
- evaluation/harness/runner.js, SHA-256 ee6e871ad26230c4073ba72151f1d6f5862c7c05074ba756bfe9b5e4e509f8f8
- evaluation/harness/test-runner-scope.js, SHA-256 eaa773a660417049759c7e8831444a2ec5e6f73174487662018d6c2f556e879c
- skills.json, SHA-256 5d61fb3440be7063b6e6f7fbda5317b72fe39a741f57bd343ddb17133a95449b; bs-typography registered as batch-1, tier standard, five patterns
- tools/peer-review.js, SHA-256 702587f408de2ff13cd994288e2b9a5da3ee2833ee9076c8ea1642670676307d
- tools/test-peer-review-scope.js, SHA-256 4dc00dffb1d46b4feafc43a9c3819dbfe8c134921afd3795bcfe5ba3709eb3d8
- docs/reviews/bs-typography/2026-12-31-advocate-prompt.md, the Gate 2 advocate prompt
- skills/bs-ui-master/SKILL.md, working-tree handoff including Phase 9 gate and item 9.4
- docs/patterns/01-behavior-constraint/hard-rules-first.md, declared pattern file
- docs/patterns/01-behavior-constraint/anti-pattern-pre-naming.md, declared pattern file
- docs/patterns/04-context-management/progressive-disclosure.md, declared pattern file
- docs/patterns/03-quality-assurance/self-review-checklist.md, declared pattern file
- docs/patterns/03-quality-assurance/verification-rules.md, declared pattern file
- AGENTS.md and README.md, registry and skill-count notes

Commands rerun:

- git rev-parse HEAD returned ba5c4f9511cdb71c46ea4f330ebfed6d625d3f95
- Recomputed the nine-file manifest; SHA-256 matched 95094c4cb1954839355710537eaf11dbb49b4db569d328b1a920b2e97a87fce5
- node tools/test-peer-review-scope.js printed PASS for exact revision, required manifest set, receipt, and current file hashes
- node evaluation/harness/test-runner-scope.js printed PASS that the runner never upgrades schema-only checks to behavioral verification
- bash tools/validate.sh skills/bs-typography/ printed 16 passed, 0 failed
- node evaluation/harness/runner.js --skill bs-typography printed EVAL_SCHEMA_ONLY, Behavior NOT_RUN, PASS bs-typography, structural score 100, five evals, happy/edge/adversarial covered
- node tools/pattern-alignment.js --strict printed PASS bs-typography with 5/5 patterns resolved and in body. The repo-wide command exited 1 because of an unrelated bs-naming drift
- bash tools/check-patterns.sh printed Ghost references 0 and Orphan active patterns 0
- git diff main -- skills/bs-ui-master/SKILL.md showed the Inter exemption, dense UI scale, multi-line measure cap, Phase 9 N/A and UNVERIFIED allowance, 9.4 Step 5 contract, and the typography handoff

Last open items independently confirmed on the current files:

- Phase 9 gate: item 9.4 may be UNVERIFIED when rendered checks could not run, or N/A when a rendered check does not apply; UNVERIFIED is never recorded as PASS
- Item 9.4: S1–S6 must PASS or be N/A; R1–R4 must PASS or N/A, or be UNVERIFIED with the reason no browser was available
- Hard Rule 3 scopes the measure cap to multi-line Latin body (`45ch`–`65ch`) and multi-line CJK body (`40ic`), and excludes labels, buttons, table cells, and navigation
- `references/cjk-mixed.md`: hanging a trailing period is allowed only when the heading has no manual `br` and stays on one line at 375px, 768px, and 1280px; `white-space: nowrap` does not stop a manual `br`
- `typo-edge` expected behavior accepts dropping the period, or hanging it only after confirming one line at three widths and no manual line break; it does not accept unconstrained optical-centering CSS

Live MDN browser-compat-data fetched for the load-bearing claims: `hanging-punctuation` and `allow-end` remain `version_added: false` in Chrome and Firefox; `text-wrap: pretty` remains Firefox false, Chrome 117, Safari 26; `text-autospace: normal` remains Chrome 140, Safari 18.4, Firefox 145; `ic` remains Chrome 106, Safari 15.4, Firefox 97; `ascent-override`, `descent-override`, and `line-gap-override` are Chrome 87, Firefox 89, Safari 27.3; `size-adjust` starts at Safari 17.

## Dimension Scores

| Dimension | Score | Key Strength | Key Concern |
|-----------|------:|--------------|-------------|
| Clarity of trigger description | 9/10 | The description names concrete triggers, the CSS deliverable, and the `bs-ui-master` exclusion for brand direction. | A docs site that mixes DENSE UI chrome and READING body still depends on the later class table to split regions. |
| Hard rules / safety gates | 9/10 | Rules 1–8 come first; specimen-trap and typography-verify both refuse a false PASS; Step 5 now allows N/A with a reason. | The CJK checklist still omits the no-manual-`br` hang condition that the reference body now states. |
| Workflow correctness | 9/10 | Classify, cheapest hierarchy, per-role spec, real-role font render, then blocking verify is a complete typography path. | DISPLAY still needs `bs-ui-master` Phase 2.3 for the ratio scale, so a typography-only agent must honor that handoff. |
| Pattern application | 9/10 | All five declared patterns appear in the body: hard rules first, ten named failures, load-on-demand references, Step 5 plus reference checklists, and PASS/FAIL/N/A/UNVERIFIED reporting. | `verification-rules` in this skill is a self-review gate rather than a grep-and-fix CI pipeline. |
| Test prompt coverage | 9/10 | Five prompts cover happy-path DENSE UI, CJK mixed text with a centered period, font swap plus the single-glyph shard, the Inter boundary, and deadline pressure to skip testing. | Gate 4 remains `EVAL_SCHEMA_ONLY`; the five oracles were not executed against a live agent in this review. |
| Bundled resources | 9/10 | `cjk-mixed.md` and `fonts-and-loading.md` carry pairing, spacing, wrap-safe hanging, subsetting, and metric overrides, each with a checklist. | The CJK checklist hang item is slightly looser than the procedure above it. |
| Maintainability | 8/10 | The main file stays at 136 lines, browser-support sentences tell the agent to re-check, and the two references have parent-skill headers. | Support versions, Inter registration names, and Safari 27.3 metric overrides will drift and need periodic refresh. |
| Production readiness | 9/10 | Gate 1 16/16, pattern alignment for this skill, schema evals, honest UNVERIFIED reporting, and a matching `bs-ui-master` 9.4 contract. | Behavioral Gate 4 is still `NOT_RUN` for the whole repository, and `HUMAN_VERIFIED` remains false. |

## Strongest Aspect

The best design move is the Step 5 verify gate that always runs static checks, forbids a rendered PASS without a browser, and now lets a check be N/A with a reason. That combination stops the two common agent failures this domain produces: claiming visual QA after only reading CSS, and forcing a system-font page with no inline code into a fake FAIL or a fake PASS on R3 or R4. The same honesty is now mirrored in `bs-ui-master` item 9.4 and the Phase 9 gate, so the parent skill cannot treat UNVERIFIED typography as a completed QA item.

## One Improvement

Add the no-manual-`br` condition to the CJK checklist hang item, so an agent that only re-reads the checklist still cannot hang a trailing period on a heading that already contains a manual line break.

## Verdict

**Verdict**: PASS

This skill is production-ready for Gate 2. Class-first defaults, hard rules, named anti-patterns, load-on-demand references, and the static-plus-rendered verify gate form a coherent typography procedure. Hard Rule 3 now caps multi-line body only. The hang path now forbids a manual `br`. `typo-edge` no longer accepts unconstrained optical-centering CSS. Item 9.4 and the Phase 9 gate allow both N/A and UNVERIFIED, and they never treat UNVERIFIED as PASS. Remaining notes are polish: a checklist echo of the hang condition, repository-wide schema-only evals, and browser-support drift. None of those notes undoes the verified contract or the skill's verification honesty.
