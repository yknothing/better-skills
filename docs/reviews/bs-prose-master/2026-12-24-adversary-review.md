# Adversary Review: bs-prose-master

**Date**: 2026-12-24
**Reviewer Role**: Adversary
**Skill**: bs-prose-master
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: 035af2c79b4f819be3ae0779e887e77b77fc9567
**Reviewed Skill SHA-256**: 45733078d83a976854e139a7f1528cbb25fb569e22af4ea4cbff4624f34a70f2
**Reviewed Manifest SHA-256**: 78152554f9a8d7131d620b3adb07e2bb5c3f12ba96f9de5c2137e772b7d670e0

## Summary

I retested two high-severity and two medium-severity findings against the written contract. The most serious risk was introducing an invented cause into a report. The written rules and cases now address all four defects. Repeated model behavior remains unverified.

## Evidence Reviewed

Full manifest receipt `78152554f9a8d7131d620b3adb07e2bb5c3f12ba96f9de5c2137e772b7d670e0` was received and independently verified.

I compared each of the eight files with its Git blob using `git show`, recalculated the file digests and recomputed the complete manifest with Python SHA-256. Both JSON files parsed and `node --check` succeeded on all four JavaScript files.

- `skills/bs-prose-master/SKILL.md` and `skills/bs-prose-master/references/anti-ai-corpus.md` supplied the rules and examples. The worked edit measures 98 and 71 body characters including punctuation.
- `skills.json` and `evaluation/datasets/batch-1-test-prompts.json` register the standard tier and six cases.
- `evaluation/harness/runner.js` and `evaluation/harness/test-runner-scope.js` distinguish schema checks from behavior. Running `node evaluation/harness/runner.js --skill bs-prose-master` returned 16 passing Gate 1 checks and six complete prompts. Evidence scope was EVAL_SCHEMA_ONLY. Behavioral verdict was NOT_RUN.
- `tools/peer-review.js` and `tools/test-peer-review-scope.js` define the receipt and disposition checks.

## Findings

### F1: A rewrite supplied missing facts [HIGH] [RESOLVED]

**Location**: SKILL.md lines 19 and 133, references/anti-ai-corpus.md lines 29–46, evaluation/datasets/batch-1-test-prompts.json lines 115–119.
**Exploit scenario**: Give the editor a draft with a relative date and an unspecified alerting failure. The earlier examples introduced a year, a duration and a routing fault absent from the draft.
**Root cause**: The reference gave concrete replacements even when the source did not identify the actor or mechanism.
**Suggested fix**: Preserve the relative date and causal claim, ask about missing context and retain the source's uncertainty. I compared the revised examples against their source sentences. The two ambiguous headings now ask for context, the date remains relative, the outage retains its stated cause without an invented step, and the English example keeps the mindset claim. The new prose-missing-evidence case explicitly tests both the year and the qualifier.

### F2: An exposed prompt was described as held out [MEDIUM] [RESOLVED]

**Location**: SKILL.md line 201, references/anti-ai-corpus.md lines 29–31, evaluation/datasets/batch-1-test-prompts.json lines 108–112.
**Exploit scenario**: A reviewer could mistake a familiar bilingual memo and its answer cues for an independent generalization test.
**Root cause**: The skill disclosed the test content while describing it as unseen. The corpus also claimed verification without a source.
**Suggested fix**: Label the shared memo as a regression case and the examples as illustrative. I verified both labels and confirmed that the schema runner makes no behavioral claim.

### F3: Preserving terminology alone could hide accidental translation [MEDIUM] [RESOLVED]

**Location**: SKILL.md lines 22 and 135, evaluation/datasets/batch-1-test-prompts.json lines 94–98.
**Exploit scenario**: Keep the English technical terms and translate the Chinese connectors or closing clause into English.
**Root cause**: The previous example emphasized terms without specifying the finer language boundaries.
**Suggested fix**: Check every connector and final clause. I compared a counterexample that translates 其次 into English with the updated prose-edge criterion. Both the criterion and the final checklist reject that edit, even with all technical terms intact.

### F4: A new heading could invent a lesson from adjacent text [HIGH] [RESOLVED]

**Location**: SKILL.md lines 112 and 133, evaluation/datasets/batch-1-test-prompts.json lines 122–126.
**Exploit scenario**: A title-only edit turns a personal sentence about inspecting goods into a general claim that four tips cannot replace inspection.
**Root cause**: The earlier instructions lacked an explicit evidence boundary for heading changes.
**Suggested fix**: Require support for each new heading claim and copy protected text verbatim. I checked the false generalization against the revised rule and prose-hybrid-heading. The four items remain unspecified, so asking which items the author means is supported. The invented lesson fails the new rule even when the body remains untouched.

## Verdict

**Verdict**: APPROVED

Approval covers the written instructions and regression contracts. The counterexamples above were checked manually against the rules. I did not run an agent trial or establish stable adoption of those rules. Human sign-off remains pending.
