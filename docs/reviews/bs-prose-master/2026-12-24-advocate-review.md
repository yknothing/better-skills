# Advocate Review: bs-prose-master

**Date**: 2026-12-24
**Reviewer Role**: Advocate
**Skill**: bs-prose-master
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: 035af2c79b4f819be3ae0779e887e77b77fc9567
**Reviewed Skill SHA-256**: 45733078d83a976854e139a7f1528cbb25fb569e22af4ea4cbff4624f34a70f2
**Reviewed Manifest SHA-256**: 78152554f9a8d7131d620b3adb07e2bb5c3f12ba96f9de5c2137e772b7d670e0

## Executive Summary

This revision lets an editor keep a columnist's voice while revising formulaic framing in the same draft. It now checks the language of each connector and closing clause, and asks editors to justify a replacement heading from the supplied text. I recommend this candidate for source registration, subject to the remaining release checks.

## Evidence Reviewed

Full manifest receipt `78152554f9a8d7131d620b3adb07e2bb5c3f12ba96f9de5c2137e772b7d670e0` was received and independently verified.

- I recomputed the eight file digests and the ordered manifest digest and checked the candidate bytes against Git. The embedded skill matches `skills/bs-prose-master/SKILL.md`.
- I compared the skill and `references/anti-ai-corpus.md` with the prior draft. The revised incident example flags a missing step without supplying an invented duration or database fault. The time reference stays relative. The English example keeps the claim about mindset. The worked example retains the author's categorical claim and its body counts are 98 and 71 characters.
- I checked the five patterns in `skills.json` and the six prose cases in `evaluation/datasets/batch-1-test-prompts.json`. The visible Mode B example is now labeled a regression case. The missing-evidence case covers relative time and uncertainty.
- I traced the two reported trial failures to the revised instructions and prompt expectations. The bilingual case now explicitly preserves the Chinese list markers and closing clause. The new hybrid case protects the exact warehouse sentence and forbids inferring a lesson about inspection from an adjacent slogan. Both changes are reflected in Step 4. I did not independently run a behavioral trial.
- `bash tools/validate.sh skills/bs-prose-master/` passed 16 checks. `node evaluation/harness/runner.js --skill bs-prose-master` reported six complete cases with `EVAL_SCHEMA_ONLY` and `NOT_RUN` for behavior.
- `node evaluation/harness/test-runner-scope.js` and `node tools/test-peer-review-scope.js` passed. I checked the receipt requirements in `tools/peer-review.js`.

## Dimension Scores

| Dimension | Score | Key Strength | Key Concern |
|---|---:|---|---|
| Clarity of trigger description | 9/10 | Concrete editing verbs and translation exclusions | Mixed authorship can be implicit |
| Hard rules / safety gates | 9/10 | Protects qualifiers, dates and attribution | Context still requires judgment |
| Workflow correctness | 9/10 | Bounded repair with explicit tradeoffs | Multi-section drafts need careful routing |
| Pattern application | 9/10 | Five documented patterns with concrete steps | Keep examples consistent across files |
| Test prompt coverage | 8/10 | Hybrid and bilingual cases specify the protected spans | Repeated behavior remains unverified |
| Bundled resources | 8/10 | Examples cover literal use and safety warnings | Ambiguous headings still need author input |
| Maintainability | 8/10 | One focused companion document | Shared examples need coordinated edits |
| Production readiness | 8/10 | Stable identity with a complete source bundle | Human review and behavioral evidence remain separate |

## Strongest Aspect

The default to Mode A protects a procurement specialist's literal use of `看货`. For an explicitly generated heading, Mode B lets the editor remove the same metaphor. This gives the editor a practical reason to check the source and audience before changing a phrase.

## One Improvement

Replay the two regressions with fresh wording. Compare the sequence of clause languages, check protected text verbatim and identify the supporting source span for each new heading. Record any failed attempts alongside successful ones.

## Verdict

**Verdict**: PASS

The candidate addresses both reported failure modes at the instruction and evaluation-contract level. This source review cannot establish stable behavior across runs. Human sign-off, installation and observed use require separate evidence.
