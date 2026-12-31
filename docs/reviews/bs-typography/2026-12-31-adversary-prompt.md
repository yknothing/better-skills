# Gate 2 — Peer Review Prompt: Adversary

You are the **adversary reviewer** for the `bs-typography` skill. Your job is to break it: find ways the skill produces wrong output, fails on edge cases, contradicts itself, has bypassable safety gates, or makes the agent worse off than no skill at all. Be ruthless.

## How to use this prompt

1. Read the SKILL.md content below in full.
2. Produce a markdown review and save it to:
   `docs/reviews/bs-typography/2026-12-31-adversary-review.md`
3. Use the **required structure** below — the validator (`tools/peer-review.js check`) will reject reviews missing required sections.

## Deep composite review scope

Do not review only the embedded SKILL.md. Read every file in this manifest plus the actual command outputs you cite. The manifest binds the requested scope; it does not claim the files are correct.

**Scope Contract Version**: 1
**Reviewed Revision to record**: ba5c4f9511cdb71c46ea4f330ebfed6d625d3f95
**Reviewed Skill SHA-256 to record**: 4d9ceb0dfdd030c8b8dc6f4e388c1bc10f03f9aad5f05a6f2785ea021d31ff75
**Reviewed Manifest SHA-256 to record**: 95094c4cb1954839355710537eaf11dbb49b4db569d328b1a920b2e97a87fce5

- `evaluation/datasets/batch-1-test-prompts.json` — `a0cc609b50c39b4e5932b5a5a8a296959853d5758e1c42d87c31fa68ab55b83d`
- `evaluation/harness/runner.js` — `ee6e871ad26230c4073ba72151f1d6f5862c7c05074ba756bfe9b5e4e509f8f8`
- `evaluation/harness/test-runner-scope.js` — `eaa773a660417049759c7e8831444a2ec5e6f73174487662018d6c2f556e879c`
- `skills.json` — `5d61fb3440be7063b6e6f7fbda5317b72fe39a741f57bd343ddb17133a95449b`
- `skills/bs-typography/SKILL.md` — `4d9ceb0dfdd030c8b8dc6f4e388c1bc10f03f9aad5f05a6f2785ea021d31ff75`
- `skills/bs-typography/references/cjk-mixed.md` — `116ce563cdfddb6e0cf79c598ea935abc15a7fd8215b632632190da81732557e`
- `skills/bs-typography/references/fonts-and-loading.md` — `c6aaed985ddcba0ca1ba529d6394bc206613d5bc863fa0fb7adfaa0a4bccd6b0`
- `tools/peer-review.js` — `702587f408de2ff13cd994288e2b9a5da3ee2833ee9076c8ea1642670676307d`
- `tools/test-peer-review-scope.js` — `4dc00dffb1d46b4feafc43a9c3819dbfe8c134921afd3795bcfe5ba3709eb3d8`

## Required structure

```markdown
# Adversary Review: bs-typography

**Date**: 2026-12-31
**Reviewer Role**: Adversary
**Skill**: bs-typography
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: ba5c4f9511cdb71c46ea4f330ebfed6d625d3f95
**Reviewed Skill SHA-256**: 4d9ceb0dfdd030c8b8dc6f4e388c1bc10f03f9aad5f05a6f2785ea021d31ff75
**Reviewed Manifest SHA-256**: 95094c4cb1954839355710537eaf11dbb49b4db569d328b1a920b2e97a87fce5

## Summary

(2-4 sentences: how many issues, of what severity, and the worst-case impact.)

## Evidence Reviewed

Full manifest receipt `95094c4cb1954839355710537eaf11dbb49b4db569d328b1a920b2e97a87fce5` was received and independently verified.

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
name: bs-typography
# tier: standard
description: "Use when setting or reviewing text in a web or app interface: type hierarchy, type scale, line length, line height, letter-spacing, line breaking (text-wrap, nbsp, nowrap), font choice and pairing, inline code sizing, Chinese–Latin mixed text, or web-font loading and layout shift. Produces concrete CSS values and a verified type spec. Not for logo design, custom lettering, or picking a brand's visual direction (that is bs-ui-master)."
---

# Typography

Typography is information transfer and attention allocation. A page with clear hierarchy tells the reader what to read first and what to skip **before they read a single word**. Every rule below serves that, and style comes second.

**Division of labor with `bs-ui-master`:** that skill owns page-level visual direction, color, brand font identity, and component states. This skill owns the text inside those decisions, including scale, measure, leading, tracking, breaking, mixed scripts, and font loading. When both apply, `bs-ui-master` sets direction first and delegates text detail here.

## Scope: classify the text before touching it

State the class first. It decides which defaults apply.

| Class | Signal | Defaults that change |
|-------|--------|----------------------|
| **DENSE UI** | Dashboards, tools, settings, chat/agent UIs, tables | Fine type scale (1px steps). Inter or Geist are valid defaults. Compact leading for logs and tables, roomier leading for answer text. |
| **READING** | Articles, docs, help, release notes | Measure and leading dominate. `text-wrap: pretty`. Serif body is an option. |
| **DISPLAY** | Landing hero, marketing, brand pages | Break headlines by meaning. Font identity and ratio scale follow `bs-ui-master` (its NO-INTER rule applies here, not to DENSE UI). |
| **CJK / MIXED** | Any Chinese/Japanese text, or Han mixed with Latin and digits | Also load [references/cjk-mixed.md](./references/cjk-mixed.md). |

A page can hold several classes (a docs site has DENSE UI chrome around READING content). Spec each region by its own class. If the class cannot be inferred, ask one question: *"Is this text mainly scanned (UI) or read (long-form)?"*

**Existing projects:** inventory the current type tokens (sizes, weights, line-heights, font stacks) first, and express the spec in them. Propose a new token only when no existing one fits, and say so.

## Hard rules

1. **Spacing before style.** Before adding a size, weight, or color, try spacing, indent, or position. A heading can share body size and weight and still read as a heading when the gap above it is several times the gap below (e.g. 24px above, 8px below). Each extra text style must name the hierarchy level it marks; if two styles mark the same level, delete one.
2. **Tight inside, loose outside.** Elements that belong together sit closer than elements that don't. A setting's label→description gap (≈4px) must be several times smaller than the item→item gap (≈24px). With this, dividers are usually unnecessary.
3. **Cap the measure with font-relative units.** Multi-line Latin body: `max-width` between `45ch` and `65ch`. Multi-line CJK body: `max-width: 40ic` (≈40 Han per line). Do not apply this cap to labels, buttons, table cells, or navigation. Note that `1ch` is the width of the digit "0" and most lowercase letters are narrower, so `65ch` fits somewhat more than 65 real characters. The visual target is two to three lowercase alphabets per line. Never cap body text with a fixed px width (it stops matching when font size changes), and never let body text run the full viewport.
4. **Unitless line-height, tuned per role.** Reading body ≈1.5–1.6. Compact UI logs and table rows ≈1.3–1.4. Large headings ≈1.1–1.25. Raise body leading when the measure grows. Never use px line-height for text that can change size, and never set leading so tight that descenders (g y p q j) clip under `overflow: hidden`.
5. **Tracking follows size.** Large display text: negative (≈`-0.02em` to `-0.03em`). Small all-caps labels: positive (≈`0.05em` to `0.1em`). Body: ≈0, or the font's recommended value at that size (Inter at 15–16px ≈`-0.011em`; do not carry that value down to 11–13px). Leave kerning to the font.
6. **Let the browser break lines well, then guard the rest.** Two-line headings: `text-wrap: balance`. Body: `text-wrap: pretty` (avoids a lone short word on the last line). Both are progressive enhancement (`text-wrap: pretty` is not supported in Firefox and only optimizes the last few lines in Chromium; unsupported browsers fall back to normal wrapping, which is acceptable). DISPLAY headlines with fixed copy: break by meaning, one phrase or sentence per line, even if the lines are unequal. Number + unit and inseparable pairs: `&nbsp;` (`128&nbsp;GB`). Avoid `text-align: justify` in narrow, responsive web columns; per-line justification opens wide word gaps.
7. **Match visual size, not nominal size.** `font-size` sets the em square, not the glyph height. When mixing fonts (body + inline code, Han + Latin, fallback + web font), compare x-height and visual weight and compensate. Starting point for a wide monospace beside a high-x-height sans body: ≈`0.875em` (14px code in 16px text), then tune by eye.
8. **Lighten text with space before color.** If body text looks too dark, first loosen tracking or leading, then lower weight (variable fonts allow in-between weights such as 450), and only then change color. `-webkit-font-smoothing: antialiased` makes text render lighter on macOS; decide it deliberately and spec it.

## Workflow

### Step 1 — Hierarchy

List the levels the region actually needs (e.g. section title, item label, item description, meta). For each level, choose the **cheapest** distinguishing means in this order: spacing/position → weight → size → color. Stop at the first one that makes the level readable in the thumbnail check (Step 5).

### Step 2 — Type scale and per-role spec

- **DENSE UI:** start from four steps, `11 / 13 / 14 / 15px`, and add `12` or `16` only when a real role needs it. Large titles are rare and jump (e.g. `20px` settings title, `30px` display). Keep 11px for secondary desktop metadata and shortcuts, never body. Check Han legibility at the smallest size if the UI is Chinese. On mobile, form inputs below 16px trigger zoom-on-focus in iOS Safari. Example role split from a well-regarded agent UI: 12px labels and file names, 13px tool-call logs (line-height ≈1.38), 14px panel titles, 15px answer body (line-height 1.6).
- **READING:** body ≈16px or larger, with measure in `ch`/`ic` so it scales with the font size; headings separated mainly by space above (rule 1), not only by size.
- **DISPLAY:** ratio scale per `bs-ui-master` Phase 2.3.

Spec every role with all of: font, size, weight, line-height, letter-spacing, max-width (if text block), space above/below. If the product respects user font scaling, express sizes in `rem` while choosing them in px.

### Step 3 — Font choice

<HARD-GATE label="specimen-trap">
Do not pick a font from its specimen page (huge short headlines on art-directed layouts). Before committing, render the candidate in the real role: a full paragraph at the real body size, and UI labels at 11–13px. Check: `I` / `l` / `1` distinguishable, `rn` does not read as `m`, paragraph gray is even. Record the result. If you cannot render, mark the choice UNVERIFIED and say so to the user, even if they asked you to skip testing.
</HARD-GATE>

- Product UI starting points: Inter, Geist (both open source). Long-form serif: Newsreader, Lora (open source); Tiempos Text (commercial license). Code, shortcuts, version numbers: a monospace; for aligned digits only, `font-variant-numeric: tabular-nums`. More options and licensing: [references/fonts-and-loading.md](./references/fonts-and-loading.md).
- Long-form in a "typewriter" voice: prefer a duospace/quattrospace design (e.g. iA Writer Duo/Quattro) over pure monospace; it reads easier.
- Two fonts at the same `font-size` can differ a full step in apparent size (at 16px, Inter x-height ≈8.7px vs Halant ≈7.3px). When swapping fonts, re-tune size by x-height.

### Step 4 — Line breaking

Apply rule 6. Then, for fixed copy, review at the three check widths (Step 5) and fix in reading order. One change reflows every later line, so re-check after each fix. Dynamic content (lists, user input, CMS) gets browser defaults plus `pretty`/`balance` only, with no per-word guards.

### Step 5 — Verify (blocking)

<HARD-GATE label="typography-verify">
Run both groups and report each item as PASS, FAIL, N/A (with the reason it does not apply), or UNVERIFIED (with the reason it could not run).

**Static checks: always run them; they need only the CSS and markup.**
- S1. Body line-height is unitless; no px line-height on resizable text.
- S2. Multi-line body `max-width` uses `ch` (45–65) or `ic` (≈40); no fixed px cap. Labels, buttons, table cells, and navigation are not capped this way.
- S3. Every number + unit in fixed copy is joined by `&nbsp;`; dynamic text has no per-word `nowrap`.
- S4. Mixed CJK text uses exactly one Han–Latin spacing method (see the reference).
- S5. Each web font has a fallback with metric overrides, or a documented reason why not.
- S6. Every text style maps to a named hierarchy level; no two styles mark the same level.

**Rendered checks: required whenever a browser or screenshot tool is available. Without one, mark them UNVERIFIED; never PASS.**
- R1. Thumbnail: shrink or blur the region until words are unreadable. Title vs body and section starts are still obvious.
- R2. At 375px, 768px, and 1280px viewports: no runt in headings or fixed copy, no split number+unit, no clipped descenders.
- R3. Inline code and Latin-in-Han look the same size as the surrounding text.
- R4. With the network throttled, the fallback does not re-wrap headings or visibly shift layout when the web font arrives.
</HARD-GATE>

## Named anti-patterns

Call these out by name in reviews.

| Name | Symptom | Fix |
|------|---------|-----|
| **Emphasis inflation** | Bold, color, and size all used in one block; nothing stands out | Remove styles until each marks a distinct level (rule 1) |
| **Spacing soup** | Equal gaps everywhere; labels float between items | Tight inside, loose outside (rule 2) |
| **Wall-to-wall line** | Body spans the full viewport; readers lose the next line | `ch` / `ic` cap (rule 3) |
| **Frozen leading** | px line-height that stops fitting when size changes | Unitless multiplier per role (rule 4) |
| **Specimen trap** | Font picked from its showcase, looks off in the product | Render in real role first (Step 3 gate) |
| **Same px, different size** | Inline code or Latin in Han looks too big or too small | Compensate by visual size (rule 7) |
| **Runt** | One short word alone on the last line of a heading or paragraph | `balance` / `pretty` / `&nbsp;` (rule 6) |
| **nowrap carpet** | `nowrap` on many words in dynamic or narrow text; ragged holes at line ends | Only for fixed copy, verified at three widths |
| **Swap jump** | Heading wraps differently on fallback, page shifts when web font arrives | Metric overrides on the fallback `@font-face` |
| **Single-glyph shard** | One Han glyph (e.g. a "中" language toggle) downloads a whole CJK font shard | System font or SVG for that glyph |

## Output format

Deliver a type spec table plus the CSS that implements it:

```
| Role | Font | Size | Weight | Line-height | Tracking | Max-width | Space above / below |
|------|------|------|--------|-------------|----------|-----------|--------------------|
| body | Inter (variable) | 15px | 450 | 1.6 | -0.011em | 65ch | 0 / 12px |
```

Then list S1–S6 and R1–R4 with PASS / FAIL / N/A / UNVERIFIED and the evidence or reason for each.

## Reference preset (multi-line body text, Inter variable)

`font-family: Inter, sans-serif; font-size: 15px; font-weight: 450; line-height: 1.6; letter-spacing: -0.011em; max-width: 65ch;` paragraph gap `12px`. Apply `max-width` only to multi-line body blocks. Do not put `65ch` on labels, buttons, table cells, or navigation. Weight 450 needs the variable build, which is registered as `InterVariable` when self-hosted from rsms.me and as `Inter` on Google Fonts; match the `font-family` to how the font is loaded. The source preset capped width at a fixed 640px; this skill expresses it in `ch` per rule 3. Use it as a starting point and tune it for the product, not as a requirement.

## Handoff

- Visual direction, color, brand font identity, full UI pipeline → `bs-ui-master`.
- Chinese/Japanese or Han–Latin mixed text → [references/cjk-mixed.md](./references/cjk-mixed.md).
- Font files, subsetting, fallback metrics, layout shift → [references/fonts-and-loading.md](./references/fonts-and-loading.md).

## Pattern Notes

- **hard-rules-first**: The eight hard rules come before the workflow, so an agent doing a one-line tweak still hits them.
- **anti-pattern-pre-naming**: Ten typography failures (Emphasis inflation, Runt, Swap jump, …) are named so reviews can cite them.
- **progressive-disclosure**: CJK specifics and font loading live in `references/` and load only when the text or task needs them.
- **verification-rules**: Step 5 is a blocking gate with static checks that always run and rendered checks that cannot report PASS without rendering.
- **self-review-checklist**: Step 5 and the checklists in both reference files serve as the self-review before delivery.

## Sources

Distilled from Cuvii, [字体排版](https://cuvii.dev/notes/zh/typography/), and its references: Matthew Butterick, *Practical Typography*; Richard Rutter, *Web Typography*; W3C *Requirements for Chinese Text Layout* (clreq); WebKit, *Better typography with text-wrap pretty*; SkyWT, *Apple 官网排版细节鉴赏*. Browser-support statements in this skill and its references reflect those sources at the time of writing; re-check current support before relying on a newer CSS feature.

```
