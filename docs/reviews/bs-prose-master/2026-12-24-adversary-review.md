# Adversary Review: bs-prose-master

**Date**: 2026-12-24
**Reviewer Role**: Adversary
**Skill**: bs-prose-master
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: fda884b0cc3f2da77da260a20ff8c363776873ca
**Reviewed Skill SHA-256**: 0a7a204697c14e39cd84419bca87cd2d5cfe29183dac89d94f8189f89677bd42
**Reviewed Manifest SHA-256**: 1bb12871d80d65bd15275e33cc0ffea4b85075f43142252778fc79c31a9b33b1

## Summary

I retested one high-severity content defect and one medium-severity evidence defect. The most serious risk was introducing an invented cause into a report. Both issues are resolved in the reviewed revision.

## Evidence Reviewed

Full manifest receipt `1bb12871d80d65bd15275e33cc0ffea4b85075f43142252778fc79c31a9b33b1` was received and independently verified.

I compared each of the eight files with its Git blob using `git show`, recalculated the file digests and recomputed the complete manifest with Python SHA-256. Both JSON files parsed and `node --check` succeeded on all four JavaScript files.

- `skills/bs-prose-master/SKILL.md` and `skills/bs-prose-master/references/anti-ai-corpus.md` supplied the rules and examples. The worked edit measures 98 and 71 body characters including punctuation.
- `skills.json` and `evaluation/datasets/batch-1-test-prompts.json` register the standard tier and five cases.
- `evaluation/harness/runner.js` and `evaluation/harness/test-runner-scope.js` distinguish schema checks from behavior. Running `node evaluation/harness/runner.js --skill bs-prose-master` returned 16 passing Gate 1 checks and five complete prompts. Evidence scope was EVAL_SCHEMA_ONLY. Behavioral verdict was NOT_RUN.
- `tools/peer-review.js` and `tools/test-peer-review-scope.js` define the receipt and disposition checks.

## Findings

### F1: A rewrite supplied missing facts [HIGH] [RESOLVED]

**Location**: SKILL.md lines 19 and 131, references/anti-ai-corpus.md lines 29–46, evaluation/datasets/batch-1-test-prompts.json lines 115–119.
**Exploit scenario**: Give the editor a draft with a relative date and an unspecified alerting failure. The earlier examples introduced a year, a duration and a routing fault absent from the draft.
**Root cause**: The reference gave concrete replacements even when the source did not identify the actor or mechanism.
**Suggested fix**: Preserve the relative date and causal claim, ask about missing context and retain the source's uncertainty. I compared the revised examples against their source sentences. The two ambiguous headings now ask for context, the date remains relative, the outage retains its stated cause without an invented step, and the English example keeps the mindset claim. The new prose-missing-evidence case explicitly tests both the year and the qualifier.

### F2: An exposed prompt was described as held out [MEDIUM] [RESOLVED]

**Location**: SKILL.md line 199, references/anti-ai-corpus.md lines 29–31, evaluation/datasets/batch-1-test-prompts.json lines 108–112.
**Exploit scenario**: A reviewer could mistake a familiar bilingual memo and its answer cues for an independent generalization test.
**Root cause**: The skill disclosed the test content while describing it as unseen. The corpus also claimed verification without a source.
**Suggested fix**: Label the shared memo as a regression case and the examples as illustrative. I verified both labels and confirmed that the schema runner makes no behavioral claim.

## Verdict

**Verdict**: APPROVED

The revised examples support the stated editing constraints. The review covers the prompt and supporting files. Human sign-off and independent behavioral evaluation remain separate.
