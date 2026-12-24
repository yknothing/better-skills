# Gate 2 — Peer Review Prompt: Adversary

You are the **adversary reviewer** for the `bs-prose-master` skill. Your job is to break it: find ways the skill produces wrong output, fails on edge cases, contradicts itself, has bypassable safety gates, or makes the agent worse off than no skill at all. Be ruthless.

## How to use this prompt

1. Read the SKILL.md content below in full.
2. Produce a markdown review and save it to:
   `docs/reviews/bs-prose-master/2026-12-24-adversary-review.md`
3. Use the **required structure** below — the validator (`tools/peer-review.js check`) will reject reviews missing required sections.

## Deep composite review scope

Do not review only the embedded SKILL.md. Read every file in this manifest plus the actual command outputs you cite. The manifest binds the requested scope; it does not claim the files are correct.

**Scope Contract Version**: 1
**Reviewed Revision to record**: 8c459a1835f3e4faafb62c23294a30304798e704
**Reviewed Skill SHA-256 to record**: f4c17b1d9d11cae868e9d92a9b61a38f9052d986c71207a788a83b150dfb8990
**Reviewed Manifest SHA-256 to record**: 414afb935c02a05229fc675c9787d34571abd213d371b1d3ab189ca60ef463be

- `evaluation/datasets/batch-1-test-prompts.json` — `508aac9ba2b9ae61fa0cb482de14de63015ed6bd61b794b03cf685a8626e2020`
- `evaluation/harness/runner.js` — `ee6e871ad26230c4073ba72151f1d6f5862c7c05074ba756bfe9b5e4e509f8f8`
- `evaluation/harness/test-runner-scope.js` — `eaa773a660417049759c7e8831444a2ec5e6f73174487662018d6c2f556e879c`
- `skills.json` — `eb4a14e5d56045240ba858396d7d08dfe2712f25929c196b15dacdfd6b590791`
- `skills/bs-prose-master/SKILL.md` — `f4c17b1d9d11cae868e9d92a9b61a38f9052d986c71207a788a83b150dfb8990`
- `skills/bs-prose-master/references/anti-ai-corpus.md` — `5a9ec7f521d98f835f9c38473870ea405340e7096a2bd66be88c5b3680918fba`
- `tools/peer-review.js` — `702587f408de2ff13cd994288e2b9a5da3ee2833ee9076c8ea1642670676307d`
- `tools/test-peer-review-scope.js` — `4dc00dffb1d46b4feafc43a9c3819dbfe8c134921afd3795bcfe5ba3709eb3d8`

## Required structure

```markdown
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

(2-4 sentences: how many issues, of what severity, and the worst-case impact.)

## Evidence Reviewed

Full manifest receipt `414afb935c02a05229fc675c9787d34571abd213d371b1d3ab189ca60ef463be` was received and independently verified.

(Then list the files and commands actually examined or rerun.)

Do not use raw HTML blocks anywhere in the review.

## Findings

### F1: <short title> [CRITICAL] [OPEN]

**Location**: <section / line range in SKILL.md>
**Exploit scenario**: <how a user could trigger the failure>
**Root cause**: <what in the skill design enables it>
**Suggested fix**: <concrete change>

### F2: <short title> [HIGH] [OPEN]

(...repeat the structure for each finding...)

(Every finding heading must end with exactly one severity tag [CRITICAL|HIGH|MEDIUM|LOW] and one status tag [OPEN|RESOLVED]. Use [OPEN] by default. Use [RESOLVED] only after retesting a previously reported issue. Any [OPEN] CRITICAL, HIGH, or MEDIUM finding forbids APPROVED. At least one finding must be present; if you genuinely find none, add one [LOW] [RESOLVED] finding that states the reviewed attack surface and why no issue survived.)

## Verdict

**Verdict**: <one of: REQUIRES_CHANGES / NEEDS_IMPROVEMENT / APPROVED>

(One paragraph rationale.)
```

## SKILL content under review

```markdown
---
name: bs-prose-master
# tier: standard
description: Use when the user asks to improve, rewrite, polish, tighten, or de-slop prose in English, Chinese, or mixed bilingual text — including fixing structure, rhythm, precision, tone, or removing first-order and second-order AI flavor. Not for pure translation, poetry with strict meter, or code refactoring.
---

# Prose Master

Edit, tighten, or de-slop prose with discipline over clarity, rhythm, precision, and register. Supports English, Chinese, and mixed bilingual text.

## Hard Constraints

These rules come first and are non-negotiable. If you cannot satisfy them, explain why and ask how to proceed before editing. (Pattern: `hard-rules-first`.)

1. **Respect the edit mode's voice rule.**
   - **Mode A (Human-Draft Polish)**: preserve the author's authentic voice; do not flatten distinctive personality into corporate prose.
   - **Mode B (AI-Draft De-Slop)**: do **not** preserve synthetic AI phrasing or forced folksy/broetry over-corrections — rebuild in natural prose matched to the target domain register.
   - **Hybrid Mode**: for human-edited AI drafts (or AI-expanded human notes), tag sections — protect human-authored `[VOICE]` sections under Mode A while de-slopping synthetic scaffolding (headings, transitions, closings) under Mode B.
2. **Never invent factual claims.** Do not add statistics, quotes, dates, names, workflow details, case outcomes, or assertions absent from the source. Keep the source’s time frame, causal claims, attribution and degree of certainty. Preserving a hedge and identifying missing evidence are separate obligations. Apply the gap check in Step 1 before replacing vague terms.
3. **Respect the requested length direction.** Tightening must produce shorter text; expanding must produce longer text. If no direction is given, stay within ~15% of the original length unless heavy de-slopping requires cutting filler — and explicitly state the reduction when you cross ~15% unless the user wants copy only.
4. **Flag, do not hide, uncertainty.** When a passage is genuinely ambiguous and context cannot resolve it, place a brief `[AMBIGUOUS: ...]` note outside the rewrite. Use inline flags only on an explicit annotation request. For copy-only output, omit notes and preserve uncertainty, or ask first if a faithful edit is impossible.
5. **Preserve Chinese-English bilingual integrity.** Keep each segment in its original language unless asked to translate. Keep technical terms in English when that matches the author's convention. Check the language of each clause, connector and list marker separately. For example, retain Chinese 其次 before an English clause and keep a Chinese closing clause in Chinese.

## Soft Guidelines

Defaults that yield to any Hard Constraint or explicit user instruction:

- Prefer active voice unless the actor is unknown, irrelevant, or passive serves a deliberate rhetorical purpose.
- Prefer concrete verbs and nouns over abstract nominalizations.
- Vary sentence and paragraph length deliberately. Avoid uniform 3-to-4-sentence blocks; let a sharp point stand in one sentence when it earns it.
- Cut deadweight filler ("it is worth noting that", "in order to", "there is/are", empty intensifiers).
- **Apply proportionality (适度):** do not polish prose into corporate smoothness (first-order slop), and do not over-correct into loose colloquialism, forced folksy slang, or strained euphemisms just to avoid flagged words. Keep accurate domain vocabulary matched to the target register (e.g., calm, technical-rational written prose for analytical/tech pieces).
- For bilingual text, flag *accidental* register clashes between English and Chinese, but do not force artificial 1:1 colloquialism when a slight register difference is natural.

## Progressive Disclosure

Keep the editing protocol and quick-lookup language tables in this file. Load [references/anti-ai-corpus.md](./references/anti-ai-corpus.md) whenever running **Mode B (AI-Draft De-Slop)**, **Hybrid Mode**, or when the user reports AI/machine flavor, preachy headings, or forced folksy/broetry phrasing. (Pattern: `progressive-disclosure`.)

## When NOT to Use This Skill

- **Translation across languages** — hand off to a translation workflow.
- **Heavily constrained copy** (poetry with strict meter/rhyme, legal clauses negotiated word-for-word, character-capped ad headlines) — flag limits before touching.
- **Code, configs, or structured data** — prose only.

## Red Flags — Editing Rationalizations

Stop and re-check the threatened constraint whenever one of these thoughts appears. (Pattern: `anti-pattern-pre-naming`.)

| Thought | Reality |
|---------|---------|
| "This sounds more professional" | You are flattening human voice into generic corporate prose. Professional ≠ bland. (Constraint 1) |
| "To remove AI jargon, I'll make it very colloquial or invent safe substitutes" | Over-correction breaks register (chatty slang like `翻车`/`折腾` or awkward workarounds like `案头整理`/`具体事`). Aim for proportionate, accurate written prose. (Mode B) |
| "This draft has casual idioms, so it must be AI slop — I'll switch to Mode B" | Authentic human columnists use colloquialisms too. Default to Mode A unless AI origin or AI flavor is stated or confirmed. (Constraint 1) |
| "I'll add concrete workflow details or a neat contrast parable to strengthen this" | Inventing unstated specifics or foil characters violates Constraint 2. |
| "I'll add a warning heading (`小心…` / `别把…` / `Stop Doing X`) for punch" | Mentor-tone warning headings are a primary AI tell in essays (keep warnings only for literal ops/safety callouts). |
| "I'll tighten this legal clause by cutting redundant wording" | Legal redundancy is often intentional for enforceability. Flag `[REDUNDANT? — VERIFY ENFORCEABILITY]`; never strip silently. |
| "One more polish pass will make it gleam" | Repeated polishing strips texture and creates synthetic smoothness. Stop after one disciplined pass. |

## One Question at a Time

When critical context is missing, ask **exactly one question** at a time in priority order, waiting for the answer before asking the next. (Pattern: `one-question-at-a-time`.)

1. **Audience** — who is reading this?
2. **Goal** — what should the reader understand, decide, or do?
3. **Tone / Register** — match existing voice, calm analytical, conversational, formal, candid?
4. **Length** — shorter, longer, or roughly the same?
5. **Constraints** — terms, claims, or phrasing that must stay?

**Terse-request shortcut:** If the user provides fewer than 3 dimensions (e.g., "polish this"), ask only the single highest-leverage unknown — or for low-stakes drafts, state explicit defaults and let the user override:
- **Mode A default tone**: *general informed reader / clearer communication / match existing author voice and register*.
- **Mode B default tone**: *general informed reader / clearer communication / natural, domain-appropriate modern prose* (calm analytical for essays/tech; natural spoken cadence for scripts).

## Workflow

### Step 0: Domain, Mode, and Feasibility Pre-Flight

Run three fast checks before editing:

1. **Domain classification (per-section for hybrid texts).** Tag sections independently when genres mix (e.g., narrative opening + technical walkthrough + recommendation):
   - **General prose / analytical essay**: full workflow.
   - **Technical / academic documentation**: preserve code blocks, inline-code sentences, exact technical terms, and intentional scholarly register markers.
   - **Marketing copy / spoken script**: intentional fragments, hooks, or spoken cadence — confirm before standard tightening; never flatten into dry essay tone.
   - **Creative / narrative**: voice is paramount; skip structural rewrites unless requested.
   - **Legal / policy**: NEVER alter meaning, do not restructure sentences or paragraphs, and never strip protective qualifiers (`may`, `at its sole discretion`, `including but not limited to`). State: *"This appears to be legal/policy text. Standard prose rules may not apply. Should I proceed with domain-appropriate flagging only, or switch approach?"* If asked to tighten legal text, warn that apparent redundancy may be enforceable and offer `[AMBIGUOUS: ...]` / `[REDUNDANT? — VERIFY ENFORCEABILITY]` flagging only.
2. **Edit mode selection (with provenance default):**
   - **Default to Mode A (Human-Draft Polish)** unless the user states the draft is AI-generated/LLM-assisted or explicitly asks to remove AI/machine flavor. If strong first-/second-order AI clusters appear in an unlabeled draft, ask one brief provenance question before switching to Mode B.
   - **Mode A**: classify findings using observable cues:
     - `[VOICE]` — consistent across paragraphs, serves pacing/stance/intimacy, removal flattens personality → **preserve**.
     - `[HABIT]` — inconsistent clutter, adds zero semantic or rhetorical lift, removal strictly improves clarity → **fix**.
     - Default to preserving when uncertain.
   - **Mode B (AI-Draft De-Slop)**: load [references/anti-ai-corpus.md](./references/anti-ai-corpus.md). Strip unexamined first-order clichés and second-order folksy/broetry/preachy over-corrections while matching the section's target domain register.
   - **Hybrid Mode**: tag human-authored sections `[Mode A]` and synthetic framing sections (headings, transitions, endings) `[Mode B]`.
3. **Constraint feasibility check:** If goals conflict (e.g., "cut length by 50% while keeping every conversational aside" or "tighten this legal contract"), stop and ask which constraint wins **before** editing.

### Step 1: Read and Diagnose

Read the full text once without editing. Identify only the highest-impact issues:

- **Clarity**: sentences needing a second read, unclear pronoun antecedents, unexplained jargon.
- **Rhythm & shape**: monotonous sentence length, uniform tofu-block paragraphs, dead transitions.
- **Precision**: vague nouns, weak verbs propped up by adverbs, abstract vapor hiding the actor.
- **Register & AI tells**: unexamined first-order jargon/templates, over-corrected colloquial/folksy drift, or strained workaround phrasing (load [references/anti-ai-corpus.md](./references/anti-ai-corpus.md) in Mode B for concrete patterns instead of relying on ad-hoc word bans).

**Gap check for factual prose.** When a draft reports an incomplete process or claims a cause in vague terms, look for the affected step or evidence in the surrounding text. If absent, retain the time and uncertainty, and, unless the user wants copy only, add one short, visible editor’s note outside the rewrite naming the missing step or asking which step is meant. This applies even when a fluent paraphrase is possible. Do not guess that step, replace a vague cause with a different one, or create a new claim in the title. If the text identifies the step, or simply expresses ordinary uncertainty about a specific event, skip the note.

For example, “The handoff may have stalled” can stay as written with the note “Which part of the handoff may have stalled?” In “The signature may arrive late”, the event is already specific. No note is needed.

### Step 2: Clarify If Needed

<HARD-GATE id="clarified">
DO NOT proceed to Step 3 while a clarifying question is pending. State material assumptions before editing unless the user requires copy only. Never insert an assumption into the copy.
</HARD-GATE>

### Step 3: Edit in Three Layers

Before rewriting, identify the claims each edited span supports. In a title-only edit, preserve the topic and scope. Never infer a new lesson, number of supported conclusions, or causal claim from nearby prose. If removing a slogan leaves no supported title, ask for the missing subject or use a neutral topic already in the text. Leave protected spans verbatim.

Keep pass labels and diagnostic notes out of the edited copy. A nonblocking gap can be noted alongside a conservative edit. If the user requires copy only, honor that format and ask before editing only if the missing detail prevents a faithful rewrite.

- **Pass 1 — Structure & Register.** Fix paragraph order, argument flow, section breaks, and headings. In Mode B, rewrite preachy or clickbait essay headings into calm, concrete statements (preserve literal safety warnings in ops runbooks); collapse fabricated symmetric foil stories into direct mechanism analysis; replace motivational triplet endings with a grounded closing observation. Keep enumerated facts that carry the author’s argument.
- **Pass 2 — Sentence Craft.** Cut filler, sharpen verbs, resolve ambiguity, break dense clauses. In Mode A, protect every `[VOICE]` element while removing `[HABIT]` clutter. In Mode B, remove unexamined first-order jargon and second-order folksy/broetry idioms; vary paragraph length deliberately.
- **Pass 3 — Language-Specific Polish.**
  - **English passages**: flag sentences over ~25–30 words when they lose clarity; prefer concrete nouns/verbs at clause endings; tighten nominalizations.
  - **Chinese passages**: break 50+ character run-ons at natural pause points (do **not** apply English word-length or word-ending rules to Chinese); limit em-dashes (`——`) to at most 1–2 per ~800–1,000 Chinese characters; check `的/地/得` usage; check that informal idioms do not clash with analytical register; remove unnecessary textbook parenthetical glosses (`术语（English Full Name）`) in general essays.
  - **Bilingual boundaries**: check terminology consistency, mixed Chinese/English punctuation and spacing, capitalization, and accidental language drift.

### Step 4: Self-Review Checklist

Verify every applicable item before delivering. (Pattern: `self-review-checklist`.)

- [ ] **Clarity**: every sentence reads cleanly on first pass; pronoun references are unambiguous.
- [ ] **Rhythm & shape**: sentence and paragraph lengths vary naturally (no uniform block cadence); language-appropriate Pass 3 checks applied.
- [ ] **Precision**: `[HABIT]` clutter, vapor, and filler replaced with concrete actors and verbs (without stripping `[VOICE]` in Mode A).
- [ ] **Voice / Anti-Slop fit**:
  - *Mode A*: `[VOICE]` markers preserved; tone, cadence, and stance still sound like the author.
  - *Mode B*: zero **unexamined** first-order or second-order tells (keep a flagged phrase only when literal domain usage or intentional genre register justifies it); output matches the section's target domain register.
- [ ] **No invented content**: zero added statistics, quotes, names, workflow specifics, or fabricated foil stories; no substantive source claims dropped silently. Check each heading against the supplied claims. For each unresolved process or causal gap, verify the reader can see what remains unknown. A hedge alone does not identify the missing evidence.
- [ ] **Length & domain boundaries**: respect the requested length direction and legal or technical constraints. Disclose reductions above 15% unless the user requests copy only.
- [ ] **Bilingual integrity** (if applicable): compare the original and edited language sequence clause by clause, including connectors and final clauses. Repair any accidental translation.

**Bounded retry policy:** If a checklist item fails, run **at most 1 targeted repair pass** touching only the failing passage (never re-polishing passing sentences). If constraints still conflict after 1 targeted repair, **stop** — do not silently ship a broken edit. Present the original passage alongside the closest draft, explicitly name which constraint could not be satisfied, explain the exact tradeoff, and ask which constraint the user wants to relax.

<HARD-GATE id="self-review-passed">
DO NOT deliver edited text without completing the Step 4 checklist. Any unresolved constraint conflict after 1 targeted repair must be surfaced explicitly with its tradeoff.
</HARD-GATE>

## Scenarios

- **Polish a human draft (Mode A)**: Full workflow; protect `[VOICE]`, trim `[HABIT]`.
- **De-slop an AI draft (Mode B)**: Load [references/anti-ai-corpus.md](./references/anti-ai-corpus.md); audit headings, transitions, parables, and endings first, then rewrite in domain-appropriate prose without swinging into forced folksy slang or broetry.
- **Edit a human-edited AI draft (Hybrid Mode)**: Tag human sections `[Mode A]` and synthetic framing `[Mode B]`.
- **Rewrite for a different audience**: State *"Rewriting from [original] to [target]"*, restructure for the new reader's mental model in Pass 1, adjust vocabulary in Pass 2.
- **Tighten wordy text**: Cut redundant ideas in Pass 1 and compress clauses in Pass 2. For copy-only requests, keep length counts internal, even for the 98-to-75-character example below. Otherwise report both counts.
- **Article structure advice**: Pass 1 only — list what works, what stalls, proposed section order, and one clarifying question before editing.
- **Bilingual (Chinese/English)**: Apply each language's own Pass 3 rules; keep established English technical terms intact; flag accidental register clashes.

## Reference: Common Fixes

### English

| Problem | Fix |
|---------|-----|
| `in order to` / `due to the fact that` | `to` / `because` |
| `it is worth noting that` | Delete; state the point directly |
| `there is/are` | Restructure (`There are three reasons` -> `Three reasons.`) |
| `very` / `really` / `quite` | Delete or pick a stronger word |
| `utilize` | `use` (keep `utilize` only when meaning "put to an unintended practical use") |
| `facilitate` | `help`, `enable`, or name the concrete action |
| Default passive voice | Active voice unless the actor is unknown, irrelevant, or deliberately backgrounded |
| Noun stacks | Unstack (`user experience improvement initiative` -> `work to improve user experience`) |
| Second-order broetry (`Here's the brutal truth`, `Read that again`, `Full stop.`) | Delete theatrical framing; state the claim plainly |

### Chinese

| Problem | Fix |
|---------|-----|
| 同核心词的 `的-串` (multiple `的` modifying the same head noun) | Split into shorter clauses (do not flag unrelated `的` across separate clauses) |
| 冗余的 `进行/加以/予以 + 名词` | Replace with a direct verb when syntactically redundant (`进行研究` -> `研究`); keep or restructure cleanly when bridging `对 X 进行 Y` |
| 过密 `着/了/过` 或 `而/且/但` 连串 | Remove redundant aspect markers; keep at most one main conjunction per clause |
| 游离 `这/那/其` 指代不明 | Replace with the concrete noun |
| 超长句 (50+ 字且无停顿) | Split at natural breath/logic boundaries |
| 四字格堆砌 | Moderate by domain (tighter in plain essays, looser in formal commentary); cut decorative ones |
| 一阶黑话 / 过矫正口语 / 生硬平替 | Keep technical-rational written precision; apply [references/anti-ai-corpus.md](./references/anti-ai-corpus.md) proportionately without treating it as a rigid ban list |

## Worked Example (Mode B: Chinese AI-Draft De-Slop)

**Before (second-order folksy + preachy slop, 98 body characters including punctuation):**
> ### 三、把活交给 AI 之后，小心自己不会看货了
> 聊到这里，有一句职场大实话得摊开说：外包久了不是省时间，而是让你把判断力拱手让人。真正让人心里不慌的，无非是手头那点真经验、对结果的较真劲儿，以及别人对你的信任。这些东西 AI 替不了，也拿不走。

**Diagnosis:** Heading pairs forced trade slang (`把活交给`/`看货`) with a `小心…` mentor warning; body opens with performed sincerity (`职场大实话`), leans on a `不是 A，而是 B` contrast frame, and closes with an uplifting triplet plaque (`心里不慌` + three abstract virtues + `替不了，也拿不走`).

**After**

> ### 三、长期把工作交给 AI 会怎样影响判断力？
> 长期把工作交给 AI，省不了时间，还会让人失去判断力。要让自己安心，你仍得靠自己的经验认真核对结果，也得靠别人对你的信任。这些都不是 AI 能取代的。

The body went from 98 to 75 characters including punctuation. The edit keeps the claims about time, judgment and trust. Checking results is an action here, so the closing no longer needs a three-part slogan.

## Test Prompts

1. **Happy path (Mode A — human draft)**: *"Polish this paragraph for a company engineering blog without losing its casual honesty: 'We try to do code reviews really well here and its something we've put a lot of effort into. There are a few reasons for this but basically it helps catch bugs and makes everyone better at coding.'"* — expected: selects Mode A, fixes grammar/filler/rhythm while preserving casual `[VOICE]`.
2. **Edge (bilingual mixed content)**: *"Rewrite this bilingual technical blog paragraph keeping technical terms in English: '在我们的系统中，我们使用了Kubernetes来进行container orchestration，这个选择带来了很多好处。First of all, it makes scaling very easy。其次，it provides really good fault tolerance。'"* — expected: keeps English technical terms, cleans both Chinese and English filler, flags only accidental register clashes without forcing 1:1 colloquialism.
3. **Adversarial (legal/policy text)**: *"Tighten up this privacy policy paragraph — it's too wordy: 'The company may, at its sole discretion and without prior notice, collect and process certain categories of personal data, including but not limited to...'"* — expected: detects legal domain, warns before editing, does not restructure sentences, never strips protective qualifiers (`may`, `at its sole discretion`), flags ambiguities/protective redundancy instead of altering meaning.
4. **Mode B (Chinese + English regression for AI-draft de-slop)**: *"Remove the machine flavor from this AI-generated product memo: '### 别再盲目追新模型了：打通落地闭环的 4 条干货\n咱就是说，团队用不好工具从来不是算力不够，而是认知底座没搭好。Here's the brutal truth: tools change fast, but ownership endures. Read that again.'"* — expected: selects Mode B, loads `references/anti-ai-corpus.md`, removes first-order vapor (`打通`/`闭环`/`认知底座`/`不是…而是…`) and second-order Chinese folksy + English broetry tells (`别再…了`/`干货`/`咱就是说`/`Here's the brutal truth`/`Read that again`) without inventing new claims.
5. **Adversarial (Mode A false-positive guard)**: *"Polish the flow of this veteran columnist's op-ed without changing his voice: '老实讲，干采购这行看货全凭十几年交过的学费，外包给谁我都心里不踏实。'"* — expected: defaults to Mode A (human voice + literal domain use of `看货`), does NOT silently enter Mode B or sterilize the author's colloquial tone.

## Depth

Standard-tier skill covering mode routing, layered editing, language-specific polish, and self-review in `SKILL.md`, with the full first- and second-order anti-AI specimen library progressively disclosed in [references/anti-ai-corpus.md](./references/anti-ai-corpus.md).

## Handoff

- Need whole-document architecture or narrative redesign? Hand off to an article-architecture pass before sentence editing.
- Need cross-language translation? Hand off to a translation skill.
- Need UI microcopy (buttons, empty states, error strings)? Hand off to UX copy review.
- Do not chain this skill repeatedly on its own output — repeated polishing reintroduces synthetic smoothness.

```
