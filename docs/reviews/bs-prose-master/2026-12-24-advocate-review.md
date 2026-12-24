# Advocate Review: bs-prose-master

**Date**: 2026-12-24
**Reviewer Role**: Advocate
**Skill**: bs-prose-master
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: 8c459a1835f3e4faafb62c23294a30304798e704
**Reviewed Skill SHA-256**: f4c17b1d9d11cae868e9d92a9b61a38f9052d986c71207a788a83b150dfb8990
**Reviewed Manifest SHA-256**: 414afb935c02a05229fc675c9787d34571abd213d371b1d3ab189ca60ef463be

## Executive Summary

I recommend accepting this revision for the source registry. The editor checks the author's evidence before sharpening a title or explaining a vague cause. The copy-only rule keeps editorial notes out of finished copy.

## Evidence Reviewed

Full manifest receipt `414afb935c02a05229fc675c9787d34571abd213d371b1d3ab189ca60ef463be` was received and independently verified.

- I compared all eight files with `git show` at the recorded revision and recomputed the file and manifest digests with Python. The prompt embeds the current `skills/bs-prose-master/SKILL.md`. I verified its links and counted 98 and 75 body characters in the worked example. The reduction exceeds 15%. The revised checklist and tightening scenario both honor Hard Constraint 3 by keeping these counts internal for copy-only requests.
- I compared `skills/bs-prose-master/references/anti-ai-corpus.md` with the mode rules. The procurement example protects literal usage. The incident example puts the question about missing evidence outside the rewrite.
- I checked the canonical path, standard tier and Batch 1 membership in `skills.json`. `node tools/pattern-alignment.js --strict` passed for all five declared patterns.
- I traced nine cases in `evaluation/datasets/batch-1-test-prompts.json` through the instructions. The bilingual case protects connectors and the closing clause. The hybrid case protects the warehouse sentence even if the heading needs clarification.
- I read `evaluation/harness/runner.js` and `evaluation/harness/test-runner-scope.js`. `node evaluation/harness/runner.js --skill bs-prose-master` reported 16 passing Gate 1 checks, nine complete cases, `EVAL_SCHEMA_ONLY` and behavior `NOT_RUN`. `node evaluation/harness/test-runner-scope.js` passed.
- I checked the receipt rules in `tools/peer-review.js` and the stale and omitted file cases in `tools/test-peer-review-scope.js`. `node tools/test-peer-review-scope.js` passed.

## Dimension Scores

| Dimension | Score | Key Strength | Key Concern |
|-----------|------:|--------------|-------------|
| Clarity of trigger description | 9/10 | Covers bilingual editing and excludes translation | Mixed authorship may need clarification |
| Hard rules / safety gates | 9/10 | Preserves attribution, timing and protected clauses | Recognizing implied claims takes judgment |
| Workflow correctness | 9/10 | One targeted repair limits repeated polishing | Long drafts may contain several unrelated gaps |
| Pattern application | 9/10 | Mode determines when to load the corpus | Register still depends on audience |
| Test prompt coverage | 8/10 | Includes gaps, named events and copy-only delivery | Format cases use different sources |
| Bundled resources | 9/10 | Literal exceptions prevent mechanical substitutions | Most worked substitutions are in Chinese |
| Maintainability | 8/10 | One focused companion reference | Examples and dataset expectations need joint review |
| Production readiness | 8/10 | Registry and contract checks agree | Human sign-off and behavior remain unverified |

## Strongest Aspect

A possible one-day delay to a named task already tells the reader what might happen. A possible gap in onboarding leaves the affected task unknown. Steps 1 and 3 explain when to ask which task is missing, where to put the note and when to omit it.

## One Improvement

Run the same onboarding sentence twice, changing only the copy-only instruction. Check that both edits preserve the week and the hedge, and that only the ordinary response includes a separate question about the missing step.

## Verdict

**Verdict**: PASS

The instructions and nine prompt contracts support source registration. I did not install the skill, run an editing agent or measure performance against a baseline.
