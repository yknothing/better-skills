# Adversary Review: bs-prose-master

**Date**: 2026-12-24
**Reviewer Role**: Adversary
**Skill**: bs-prose-master
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: 8c459a1835f3e4faafb62c23294a30304798e704
**Reviewed Skill SHA-256**: f4c17b1d9d11cae868e9d92a9b61a38f9052d986c71207a788a83b150dfb8990
**Reviewed Manifest SHA-256**: 414afb935c02a05229fc675c9787d34571abd213d371b1d3ab189ca60ef463be

## Summary

I retested one low-severity finding about unwanted length reports in copy-only edits. Both affected instructions now preserve the requested delivery format. I found no remaining blocker in the reviewed material.

## Evidence Reviewed

Full manifest receipt `414afb935c02a05229fc675c9787d34571abd213d371b1d3ab189ca60ef463be` was received and independently verified.

- I recalculated the receipt and all eight file digests with Python `hashlib.sha256`, compared the files with `git show` at the recorded revision, and checked the embedded skill body. The description has 302 characters. I counted 98 and 75 body characters in the worked example, including punctuation.
- I read `skills/bs-prose-master/SKILL.md`, `skills/bs-prose-master/references/anti-ai-corpus.md`, `skills.json` and `evaluation/datasets/batch-1-test-prompts.json`. I traced all nine prose cases against the instructions. A vague onboarding gap warrants a separate question, a possible delay in a named step needs none, and a title-only request cannot turn the protected line about inspecting goods into a new lesson. The bilingual check covers connectors and the final clause. The policy example stops at flagging.
- I read `tools/peer-review.js`, `tools/test-peer-review-scope.js`, `evaluation/harness/runner.js` and `evaluation/harness/test-runner-scope.js`. Both `node tools/test-peer-review-scope.js` and `node evaluation/harness/test-runner-scope.js` passed.
- `bash tools/validate.sh skills/bs-prose-master/` passed 16 checks, including the resource link and five pattern references. `node evaluation/harness/runner.js --skill bs-prose-master` reported nine well-formed cases, `EVAL_SCHEMA_ONLY` and behavior `NOT_RUN`. I did not execute a separate editing agent or compare a baseline.

## Findings

### F1: Copy-only tightening could append counts [LOW] [RESOLVED]

**Location**: SKILL.md lines 20, 118, 138 and 153.
**Exploit scenario**: Ask for only the rewritten body of the worked example. The 98-to-75 character edit exceeds the 15 percent disclosure threshold, so the previous checklist could add unwanted commentary.
**Root cause**: The checklist and tightening scenario previously omitted the exception in Hard Constraint 3.
**Suggested fix**: Retain the revised exception in both places. I checked both lines with Python assertions, independently measured a 23.47 percent reduction and traced the contrasting instructions. The copy-only path keeps counts internal and ordinary tightening still reports both counts.

## Verdict

**Verdict**: APPROVED

The checklist and the tightening example now agree with the copy-only rule. The reviewed text distinguishes factual gaps from ordinary uncertainty and protects authorship and language boundaries. This approval covers the reviewed instructions and integration only. Human sign-off and behavioral performance remain unverified.
