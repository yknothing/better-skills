# Gate 2 Advocate Review: bs-prose-master

**Date**: 2026-12-22
**Reviewer Role**: Advocate
**Skill**: bs-prose-master
**HUMAN_VERIFIED**: false

## Executive Summary

The 2026-12-22 upgrade turns `bs-prose-master` from an ambitious general prose editor into a disciplined, bilingual, anti-slop editing system. It resolves the structural tensions identified in the 2026-06-17 review cycle (voice-vs-habit conflict, forced single-domain tagging, brittle numeric voice fingerprinting, over-rigid Chinese rules, terse-request friction, and missing worked examples) while introducing two high-value capabilities: an explicit **Mode A / Mode B** editing split and a progressively disclosed **first-order vs. second-order anti-AI corpus** (`references/anti-ai-corpus.md`).

- **Files Reviewed**: `skills/bs-prose-master/SKILL.md`, `skills/bs-prose-master/references/anti-ai-corpus.md`
- **Overall Score**: **66 / 70**
- **Verdict**: **PASS** (production-ready; minor non-blocking suggestions below)

---

## Dimension-by-Dimension Evaluation

### 1. Trigger Quality — 9 / 10

**Strengths**
- **Sharp positive and negative boundaries**: The frontmatter `description` names concrete editing actions (`improve, rewrite, polish, tighten, or de-slop`), language scope (`English, Chinese, or mixed bilingual text`), and explicit exclusions (`Not for pure translation, poetry with strict meter, or code refactoring`), reinforced by a dedicated `When NOT to Use This Skill` section.
- **De-slop discoverability**: Naming `de-slop` and `first-order and second-order AI flavor` directly captures the high-frequency user intent of removing machine tone.
- **Terse-request shortcut**: Preserves the 5-level `One Question at a Time` priority ladder while adding a practical shortcut for `< 3` specified dimensions, staying aligned with `<HARD-GATE id="clarified">`.

**Concrete Improvement**
- Consider adding brief Chinese intent cues or testing recall on Chinese-only requests (`润色`, `去 AI 味`, `降机味`).

### 2. Hard Constraints & Mode A/B Split — 10 / 10

**Strengths**
- **Clean dissolution of the Voice Paradox**: Splitting Hard Constraint 1 into **Mode A (Human-Draft Polish)** and **Mode B (AI-Draft De-Slop)** directly solves the core failure mode where preserving an AI draft's voice locks in machine flavor.
- **Expanded anti-fabrication guardrails**: Hard Constraint 2 explicitly forbids inventing `statistics, quotes, dates, names, case outcomes, or assertions`.
- **Collision-resistant ambiguity marking & calibrated length tolerance**: Upgrades the primary marker to `[AMBIGUOUS: ...]` and sets a realistic `~15%` default length window with disclosure on heavy de-slopping.
- **Pre-named rationalizations**: The 7-row `Red Flags` table intercepts both corporate flattening and second-order folksy/preachy over-corrections.

**Concrete Improvement**
- Add a 1-line tie-breaker for **hybrid human + AI drafts** (preserve the author's voice under Mode A while selectively stripping synthetic scaffolding under Mode B).

### 3. Domain Detection & Pre-Flight — 9 / 10

**Strengths**
- **Per-section classification for hybrid texts**: Eliminates forced single-label misclassification on real-world mixed articles.
- **Actionable Mode A tagging (`[VOICE]` vs. `[HABIT]`)** with a safe preservation default.
- **Up-front Constraint Feasibility Check**: Detects conflicting constraints before spending editing passes.
- **Hardened Legal/Policy boundary**: Explicitly preserves protective qualifiers (`may`, `at its sole discretion`, `including but not limited to`) and warns before tightening legal clauses.

**Concrete Improvement**
- Clarify how academic/research prose maps onto Step 0 so formal scholarly register markers stay intact.

### 4. Three-Pass Editing & Language Separation — 9 / 10

**Strengths**
- **Mode-aware layered workflow**: Pass 1 catches structural AI tells (preachy headings, fabricated symmetric foil stories, motivational triplet endings) before sentence-level craft.
- **Strict English/Chinese separation in Pass 3**: Explicitly forbids cross-applying English syllable or word-ending rules to Chinese; introduces Chinese-native checks (50+ char run-ons, `——` cap, register clash, unnecessary textbook gloss removal).
- **Linguistically accurate Common Fixes tables**: Fixes prior false positives on `utilize`, `的-串`, `进行/加以/予以`, `四字格`, and bilingual register alignment.
- **Pragmatic qualitative voice check**: Removes brittle, gameable LLM-computed ±20% numeric fingerprints.

**Concrete Improvement**
- Add a brief cue for mixed EN/ZH punctuation/spacing and common Chinese `的/地/得` errors.

### 5. Anti-AI First/Second-Order Corpus — 10 / 10

**Strengths**
- **High-leverage progressive disclosure**: Keeps `SKILL.md` lean while loading `references/anti-ai-corpus.md` on demand for Mode B.
- **Operationally vital taxonomy**: Naming **Second-Order AI Slop** (forced folksy slang + preachy warning headings + symmetric parables + uplifting triplet endings) addresses a real over-correction trap that conventional de-AI lists miss.
- **Anti-dogmatic calibration**: Opens with function-over-blacklist guidance and closes with *"Plain does not mean folksy. Serious does not mean bureaucratic."* -> **quiet precision**.

**Concrete Improvement**
- Add 3–4 parallel **English second-order tells** in Section 2 of `references/anti-ai-corpus.md` for full English/Chinese symmetry.

### 6. Self-Review Checklist & Bounded Retry — 10 / 10

**Strengths**
- Full traceability to Hard Constraints enforced by `<HARD-GATE id="self-review-passed">`.
- Conflict-aware bounded retry (`1` for structural conflict, `2` for prose polish) that refuses to deliver silently broken text.
- Explicit anti-chaining discipline preventing over-polish loops.

### 7. Worked Example & Test Coverage — 9 / 10

**Strengths**
- Concrete Mode B Chinese worked example (`把活交给 AI 之后，小心自己不会看货了` → `外包久了，判断力会悄悄退化`) demonstrates quiet precision immediately.
- 4-prompt test suite exercises Mode A, bilingual mixed text, legal adversarial tightening, and Mode B combined first-/second-order de-slop.

**Concrete Improvement**
- Consider adding a 5th test prompt for English Mode B de-slop or a Step 0 conflicting-constraint pre-flight.

---

## Summary Table

| Dimension | Score | Key Strength | Concrete Improvement |
|---|---|---|---|
| 1. Trigger Quality | 9/10 | Crisp scope, `de-slop` keywords, terse-request shortcut | Brief Chinese intent cues (`润色`/`去 AI 味`) |
| 2. Hard Constraints & Mode A/B Split | 10/10 | Mode A/B split resolves Voice Paradox; anti-pattern table | 1-line tie-breaker for hybrid human+AI drafts |
| 3. Domain Detection & Pre-Flight | 9/10 | Per-section hybrid tagging, `[VOICE]`/`[HABIT]`, feasibility check | Clarify mapping for academic/research prose |
| 4. Three-Pass Editing & Language Separation | 9/10 | Clean EN/ZH Pass 3 split; linguistically accurate Chinese rules | Cue for EN/ZH punctuation/spacing & `的/地/得` |
| 5. Anti-AI First/Second-Order Corpus | 10/10 | First- vs. second-order slop model + verified field specimens | Add parallel English second-order tells in §2 |
| 6. Self-Review Checklist & Bounded Retry | 10/10 | Hard-gated traceability, 1/2-retry cap, anti-chaining rule | None blocking |
| 7. Worked Example & Test Coverage | 9/10 | Sharp Mode B worked example + 4-path test matrix | Optional 5th prompt for EN Mode B or Step 0 conflict |
| **Total** | **66/70** | | |

## Verdict

**PASS.** The 2026-12-22 revision of `bs-prose-master` resolves the major architectural critiques from the 2026-06-17 review cycle and establishes a reusable Mode A/B + first-/second-order anti-AI editing workflow via progressive disclosure.
