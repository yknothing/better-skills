# Adversary Review: bs-prose-master

**Date**: 2026-12-22
**Reviewer Role**: Adversary
**Skill**: bs-prose-master
**HUMAN_VERIFIED**: false
**Verdict**: REQUIRES CHANGES -> **RESOLVED IN REVISION 2 (2026-12-22)**

---

## Summary

The 2026-12-22 Mode A/B + `references/anti-ai-corpus.md` upgrade resolved 6 of 9 findings from the 2026-06-17 review cycle, while introducing 3 HIGH and 4 MEDIUM findings centered on Mode A/B routing ambiguity, unqualified second-order blacklist gating, missing English second-order slop, and a self-contradictory Worked Example.

Overall initial review: **0 CRITICAL, 3 HIGH, 4 MEDIUM, 2 LOW** findings. All 3 HIGH, 4 MEDIUM, and LOW-1 findings were addressed immediately in Revision 2 (see Resolution Log below).

---

## Prior-Finding Resolution Matrix (vs. `2026-06-17-adversary-review.md`)

| Prior ID | Prior Finding | Status (Initial 12-22) | Status (After Rev 2) |
|---|---|---|---|
| **CRITICAL-1** | Voice Preservation Paradox | PARTIALLY RESOLVED | **RESOLVED** (Mode A default + Hybrid A/B + observable `[VOICE]`/`[HABIT]` cues + Mode A Precision scoping) |
| **CRITICAL-2** | Retry Cap Delivers Known-Broken Output | PARTIALLY RESOLVED | **RESOLVED** (Step 0.3 feasibility check + 1 targeted repair pass + explicit conflict handoff without "conflict-free" wording) |
| **HIGH-1** | Fingerprint Metrics Gameable at 20% | RESOLVED | **RESOLVED** |
| **HIGH-2** | Forced Single-Classification Domain Detection | RESOLVED | **RESOLVED** |
| **HIGH-3** | Chinese Rules Linguistically Questionable | RESOLVED | **RESOLVED** |
| **HIGH-4** | Bilingual Register Matching Flawed | RESOLVED in SKILL.md / stale in evals | **RESOLVED** (synced `evaluation/datasets/batch-1-test-prompts.json`) |
| **MEDIUM-1** | `"utilize"` -> `"use"` Overbroad | RESOLVED | **RESOLVED** |
| **MEDIUM-2** | Legal Text + Tightening Contradiction | RESOLVED | **RESOLVED** (+ restored non-restructuring & distinct `[REDUNDANT? — VERIFY ENFORCEABILITY]` tag) |
| **MEDIUM-3** | "One Question at a Time" Too Slow | RESOLVED (with tone-default regression) | **RESOLVED** (mode-split tone defaults) |

---

## Findings Identified & Resolution Log (2026-12-22)

### HIGH Findings

1. **HIGH-1: Mode A vs. Mode B Routing Ambiguity, Binary Lock-In & Folksy-Human False Positives**
   - *Vulnerability*: No provenance default on unlabeled drafts; binary mode lock-in broke human-edited AI drafts; `anti-ai-corpus.md` §4 hardcoded analytical `quiet precision` onto scripts/marketing.
   - *Resolution in Rev 2*: Added explicit provenance default (default to Mode A unless AI origin / AI flavor is stated or confirmed), added **Hybrid Mode** per-section A/B tagging, scoped `quiet precision` to analytical/technical domains in `anti-ai-corpus.md` §4, and added Test Prompt #5 (Mode A colloquial false-positive guard).

2. **HIGH-2: `anti-ai-corpus.md` Banned-Word Weaponization, Missing English Second-Order Slop & Single-Topic Over-Fitting**
   - *Vulnerability*: Step 4 omitted `"unexamined"` before second-order tells (risking deletion of literal `看货` or runbook `小心` warnings); `anti-ai-corpus.md` §2 lacked English second-order slop (broetry / *"Here's the brutal truth"* / *"Read that again"*); §3 specimens came from one narrow topic.
   - *Resolution in Rev 2*: Qualified Step 4 Mode B checklist to *"zero **unexamined** first-order or second-order tells (keep only when literal domain usage or intentional genre register justifies it)"*; added full English second-order slop column in §2; diversified §3 across ops/engineering and English broetry plus an explicit Literal/Valid Exceptions subsection.

3. **HIGH-3: Flagship Worked Example Violated HC2, HC3, and `anti-ai-corpus.md` §1**
   - *Vulnerability*: The initial Worked Example's After text invented unstated workflow scope (`初稿和初审`), silently dropped three source virtues, stacked two contrast frames (`不只是…也…`, `不在…而在…`), and omitted HC3's >15% shrinkage disclosure.
   - *Resolution in Rev 2*: Rewrote the Worked Example so it preserves every source claim without inventing specifics, eliminates back-to-back contrast frames, and explicitly demonstrates HC3's length disclosure (`-29%`).

### MEDIUM & LOW Findings

4. **MEDIUM-1**: Terse-request shortcut defaulted to `restrained modern prose` even in Mode A. -> *Resolved*: split shortcut defaults by Mode A (`match existing voice`) vs. Mode B (`natural, domain-appropriate modern prose`).
5. **MEDIUM-2**: Step 4 retry policy contained `"conflict-free"` oxymoron and allowed 2 polish retries colliding with single-pass anti-over-polish rule. -> *Resolved*: capped at **1 targeted repair pass** touching only the failing passage, with honest conflict-handoff wording.
6. **MEDIUM-3**: `[VOICE]`/`[HABIT]` lacked observable criteria; Pass 3 used error-prone English syllables (`~35`) and undefined Chinese `"per page"`. -> *Resolved*: added 2-line `[VOICE]`/`[HABIT]` criteria, switched English Pass 3 to `~25–30 words`, Chinese `——` cap to `1–2 per ~800–1,000 Chinese characters`, and added `的/地/得` + mixed punctuation checks.
7. **MEDIUM-4**: `evaluation/datasets/batch-1-test-prompts.json` (`prose-edge` / `prose-adversarial`) drifted from `SKILL.md`, and Test Prompt #4 had verbatim memorization leakage from `anti-ai-corpus.md` §3. -> *Resolved*: synced `batch-1-test-prompts.json` and replaced Test Prompt #4 with a held-out bilingual AI-draft memo.
8. **LOW-1**: Restored *"do not restructure sentences or paragraphs"* for Legal/policy text and separated `[REDUNDANT? — VERIFY ENFORCEABILITY]` from `[AMBIGUOUS: ...]`.
9. **LOW-2**: Public-repo privacy & leak scan passed (`0` blocking, `0` warnings).
