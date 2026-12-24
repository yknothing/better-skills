# Advocate Review: bs-prose-master

**Date**: 2026-12-24
**Reviewer Role**: Advocate
**Skill**: bs-prose-master
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: fda884b0cc3f2da77da260a20ff8c363776873ca
**Reviewed Skill SHA-256**: 0a7a204697c14e39cd84419bca87cd2d5cfe29183dac89d94f8189f89677bd42
**Reviewed Manifest SHA-256**: 1bb12871d80d65bd15275e33cc0ffea4b85075f43142252778fc79c31a9b33b1

## Executive Summary

This revision lets an editor keep a columnist's voice while revising formulaic framing in the same draft. It strengthens the rules for attribution, certainty and missing evidence. I recommend this candidate for source registration, subject to the remaining release checks.

## Evidence Reviewed

Full manifest receipt `1bb12871d80d65bd15275e33cc0ffea4b85075f43142252778fc79c31a9b33b1` was received and independently verified.

- I recomputed the eight file digests and the ordered manifest digest and checked the candidate bytes against Git. The embedded skill matches `skills/bs-prose-master/SKILL.md`.
- I compared the skill and `references/anti-ai-corpus.md` with the prior draft. The revised incident example flags a missing step without supplying an invented duration or database fault. The time reference stays relative. The English example keeps the claim about mindset. The worked example retains the author's categorical claim and its body counts are 98 and 71 characters.
- I checked the five patterns in `skills.json` and the five prose cases in `evaluation/datasets/batch-1-test-prompts.json`. The visible Mode B example is now labeled a regression case. The new missing-evidence case tests relative time and uncertainty.
- `bash tools/validate.sh skills/bs-prose-master/` passed 16 checks. `node evaluation/harness/runner.js --skill bs-prose-master` reported five complete cases with `EVAL_SCHEMA_ONLY` and `NOT_RUN` for behavior.
- `node evaluation/harness/test-runner-scope.js` and `node tools/test-peer-review-scope.js` passed. I checked the receipt requirements in `tools/peer-review.js`.

## Dimension Scores

| Dimension | Score | Key Strength | Key Concern |
|---|---:|---|---|
| Clarity of trigger description | 9/10 | Concrete editing verbs and translation exclusions | Mixed authorship can be implicit |
| Hard rules / safety gates | 9/10 | Protects qualifiers, dates and attribution | Context still requires judgment |
| Workflow correctness | 9/10 | Bounded repair with explicit tradeoffs | Multi-section drafts need careful routing |
| Pattern application | 9/10 | Five documented patterns with concrete steps | Keep examples consistent across files |
| Test prompt coverage | 8/10 | Missing evidence now has a dedicated case | Hybrid selection needs a paired test |
| Bundled resources | 8/10 | Examples cover literal use and safety warnings | Ambiguous headings still need author input |
| Maintainability | 8/10 | One focused companion document | Shared examples need coordinated edits |
| Production readiness | 8/10 | Stable identity with a complete source bundle | Human review and behavioral evidence remain separate |

## Strongest Aspect

The default to Mode A protects a procurement specialist's literal use of `看货`. For an explicitly generated heading, Mode B lets the editor remove the same metaphor. This gives the editor a practical reason to check the source and audience before changing a phrase.

## One Improvement

Add a mixed-authorship case to the dataset. Pair a signed paragraph with an explicitly generated heading and require the edit to preserve the original author’s wording while revising the heading.

## Verdict

**Verdict**: PASS

The final candidate asks for clarification on both ambiguous headings and retains the stated causal link in the incident example. The source concerns raised during review are resolved. This assessment covers the source revision only. Human sign-off, installation and observed use require separate evidence.
