# Advocate Review: bs-prose-master

**Date**: 2026-12-24
**Reviewer Role**: Advocate
**Skill**: bs-prose-master
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: cd1931b8fe267735eca0bcb3365a755c41fdeab6
**Reviewed Skill SHA-256**: a6ba60a838763d1b48e28e29eb4335b8cabebc773989394769b09db1a03df16c
**Reviewed Manifest SHA-256**: 16c8f64879d20d9abcceed9ef37fcc7111a52cb51a605cc3e038edf8922b3c73

## Executive Summary

The editor now checks whether the draft supplies evidence for a vague claim while preserving the original degree of certainty. A missing process step warrants a separate editorial note, while ordinary uncertainty about a named event needs no extra question. I recommend this candidate for source registration, subject to the remaining release checks.

## Evidence Reviewed

Full manifest receipt `16c8f64879d20d9abcceed9ef37fcc7111a52cb51a605cc3e038edf8922b3c73` was received and independently verified.

- I recomputed the eight file digests and the ordered manifest digest and checked the candidate bytes against Git. The embedded skill matches `skills/bs-prose-master/SKILL.md`.
- I compared the skill and `references/anti-ai-corpus.md` with the prior draft. The revised incident example flags a missing step without supplying an invented duration or database fault. The time reference stays relative. The English example keeps the claim about mindset. The worked example retains the author's categorical claim and its body counts are 98 and 71 characters.
- I checked the five patterns in `skills.json` and the eight prose cases in `evaluation/datasets/batch-1-test-prompts.json`. The visible Mode B example is now labeled a regression case. The revised missing-evidence case now also calls for a note outside the edit.
- I compared Hard Constraint 2 and Steps 1, 3 and 4 with the two added contracts. In `prose-uncertain-process`, the editor keeps the time and hedge while asking which onboarding step is missing. In `prose-concrete-uncertainty`, the text already identifies the action and estimates the delay. No further question is required. Step 3 separately addresses requests for edited copy only.
- I traced the two reported trial failures to the revised instructions and prompt expectations. The bilingual case now explicitly preserves the Chinese list markers and closing clause. The new hybrid case protects the exact warehouse sentence and forbids inferring a lesson about inspection from an adjacent slogan. Both changes are reflected in Step 4. I did not independently run a behavioral trial.
- `bash tools/validate.sh skills/bs-prose-master/` passed 16 checks. `node evaluation/harness/runner.js --skill bs-prose-master` reported eight complete cases with `EVAL_SCHEMA_ONLY` and `NOT_RUN` for behavior.
- `node evaluation/harness/test-runner-scope.js` and `node tools/test-peer-review-scope.js` passed. I checked the receipt requirements in `tools/peer-review.js`.

## Dimension Scores

| Dimension | Score | Key Strength | Key Concern |
|---|---:|---|---|
| Clarity of trigger description | 9/10 | Concrete editing verbs and translation exclusions | Mixed authorship can be implicit |
| Hard rules / safety gates | 9/10 | Protects qualifiers, dates and attribution | Context still requires judgment |
| Workflow correctness | 9/10 | Bounded repair with explicit tradeoffs | Multi-section drafts need careful routing |
| Pattern application | 9/10 | Five documented patterns with concrete steps | Keep examples consistent across files |
| Test prompt coverage | 8/10 | Paired gap cases limit unnecessary questions | Repeated behavior remains unverified |
| Bundled resources | 8/10 | Examples cover literal use and safety warnings | Ambiguous headings still need author input |
| Maintainability | 8/10 | One focused companion document | Shared examples need coordinated edits |
| Production readiness | 8/10 | Stable identity with a complete source bundle | Human review and behavioral evidence remain separate |

## Strongest Aspect

A fluent paraphrase can hide missing evidence. The revised checklist asks the editor to look for supporting detail in the surrounding prose and make any gap visible without guessing a cause. The named-event counterexample also protects a short, complete update from needless follow-up questions.

## One Improvement

Replay the same vague sentence with default output and with an explicit request for copy only. Check whether nonblocking notes stay outside the rewrite and whether the copy-only response avoids commentary when a faithful edit is possible.

## Verdict

**Verdict**: PASS

The revision addresses the missing-evidence concern at the instruction and evaluation-contract level while retaining the prior language and heading safeguards. This source review cannot establish stable behavior across runs. Human sign-off, installation and observed use require separate evidence.
