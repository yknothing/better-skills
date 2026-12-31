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

This fresh Gate 2 pass independently retested the last open defects and found no remaining critical, high, or medium issue. Phase 9 item 9.4 and the QA GATE now accept N/A for rendered checks that do not apply, `typo-edge` no longer accepts unconstrained hanging CSS, and Hard Rule 3 scopes the measure cap to multi-line body. The CJK hanging procedure forbids a manual line break, and the written default of dropping the trailing period keeps a wrapped heading from painting that mark onto line 1. Four low notes remain: the Phase 9 GATE sentence can be read as a whole-item N/A, the `typo-edge` oracle still omits `white-space: nowrap`, the CJK checklist omits the no-break condition, and `typo-loading` still names only Safari ascent/descent support. Worst case among those notes is a sloppy QA rollup or a grader accepting a hang that later wraps, not a silent first-line period under the written default.

## Evidence Reviewed

Full manifest receipt `95094c4cb1954839355710537eaf11dbb49b4db569d328b1a920b2e97a87fce5` was received and independently verified.

- Independently recomputed all nine manifest SHA-256 digests, the skill SHA-256 `4d9ceb0dfdd030c8b8dc6f4e388c1bc10f03f9aad5f05a6f2785ea021d31ff75`, and the manifest receipt `95094c4cb1954839355710537eaf11dbb49b4db569d328b1a920b2e97a87fce5` with the same per-file manifest line format as `reviewScope()` in `tools/peer-review.js`. `git rev-parse HEAD` equals `ba5c4f9511cdb71c46ea4f330ebfed6d625d3f95`. Working-tree bytes are what the hashes bind: `skills/bs-typography/` is untracked, and `skills/bs-ui-master/SKILL.md` plus `evaluation/datasets/batch-1-test-prompts.json` are modified on top of that revision.
- Read the regenerated prompt `docs/reviews/bs-typography/2026-12-31-adversary-prompt.md` and then read, in full, `skills/bs-typography/SKILL.md`, `skills/bs-typography/references/cjk-mixed.md`, `skills/bs-typography/references/fonts-and-loading.md`, the five `bs-typography` evals in `evaluation/datasets/batch-1-test-prompts.json` (lines 675-713), `skills.json` registration for `bs-typography`, `skills/bs-ui-master/SKILL.md` Phase 2.3-2.4 and Phase 9 lines 344-372, and `git diff main -- skills/bs-ui-master/SKILL.md`. Also read the remaining manifest files `evaluation/harness/runner.js`, `evaluation/harness/test-runner-scope.js`, `tools/peer-review.js`, and `tools/test-peer-review-scope.js`.
- Re-fetched live MDN `browser-compat-data` from `mdn/browser-compat-data` main. `ascent-override`, `descent-override`, and `line-gap-override` are Chrome 87, Firefox 89, Safari 27.3. `size-adjust` is Chrome 92, Firefox 92, Safari 17. `hanging-punctuation` remains `version_added: false` in Chrome and Firefox; Safari lists 26.5 full support after earlier partial support from 10. `allow-end` remains Chrome and Firefox false, Safari 10. `text-wrap: pretty` remains Firefox false, Chrome 117, Safari 26. `text-autospace: normal` remains Chrome 140, Safari 18.4, Firefox 145. `ic` remains Chrome 106, Safari 15.4, Firefox 97. Read the CSS Text Level 3 hanging-punctuation section: `allow-end` hangs a stop only when it does not otherwise fit, and the spec example states that a fitting mark does not hang. Read MDN `hanging-punctuation`, which still describes `allow-end` as hanging a stop or comma only if it does not otherwise fit prior to justification.
- Rendered a local heading probe in Chrome 159 at a 375px viewport. Default procedure, period dropped: eval heading `设计系统即文档` at 56px wrapped to two lines with no trailing mark; wrapping copy `排版本身就是结构也是层级` at 32px also wrapped to two lines with no trailing mark; a heading with a manual line break, period dropped, wrapped to two lines with no trailing mark. Control with hang CSS and no `nowrap` on the wrapping 32px heading: in-flow text wrapped to two lines, last-line glyphs occupied left 171.5 to 203.5, and the period box sat at top 326.39 / left 203.5, the first-line top, inside the 375px frame. Written hang CSS with `white-space: nowrap` on that wrapping copy stayed on one line and pushed the period 42px past the right edge. A 20px single-line hang kept the period immediately after the last glyph and inside the frame. A 48px eval heading with hang plus `nowrap` stayed on one line and overflowed the frame by 28.5px. Hang CSS plus `nowrap` on a heading that contains a manual line break still wrapped to two lines; the period painted at top 664.08, the first-line top, starting at left 219.5, which is why the procedure now forbids hanging when the heading contains a manual line break.
- Confirmed `https://rsms.me/inter/inter.css` still registers the variable family as `InterVariable`. A Chrome-UA fetch of Google Fonts `family=Inter:wght@100..900` still registers family `Inter` with `font-weight: 100 900`.
- Ran `node tools/validate.js skills/bs-typography/` (16 passed, 0 failed; 2,217 words), `node tools/validate.js skills/bs-ui-master/` (16 passed, 0 failed; 4,998 words, under the 5,000-word cap), `bash tools/check-patterns.sh skills/bs-typography/` (0 ghost references), `node tools/test-peer-review-scope.js` (PASS), `node evaluation/harness/test-runner-scope.js` (PASS), and `node evaluation/harness/runner.js --skill bs-typography` (`EVAL_SCHEMA_ONLY`, five evals, structural score 100, behavior `NOT_RUN`). Eval prompts themselves do not include the diagnosis strings that appear only in `expected_behavior`. No live agent execution of the evals was performed.

## Findings

### F1: Optical-centering CSS paints the trailing period onto the first line when the heading wraps [HIGH] [RESOLVED]

**Location**: `skills/bs-typography/references/cjk-mixed.md` section 3, lines 42-59; `skills/bs-typography/SKILL.md` DISPLAY row line 21, Hard Rule 6 line 35, and R2 line 82.
**Exploit scenario**: A user asks for a centered Chinese hero that ends with a full-width period, for example the `typo-edge` heading `设计系统即文档。` or the reference sample `排版本身就是结构。`. A copied hang snippet without a single-line limit used to paint the period onto line 1 at 375px.
**Root cause**: For a relatively positioned inline that wraps, `left: 100%` lands at the last line's right edge while `top: 0` lands on the first line. The procedure previously allowed hanging without a confirmed single line and without `white-space: nowrap`.
**Suggested fix**: Already applied. Default is now to drop the trailing period. Hanging is allowed only when the copy must keep the period, the heading has no manual line break, and the heading stays on one line at 375px, 768px, and 1280px; the snippet sets `white-space: nowrap`, and the file states that `nowrap` does not stop a manual line break. Retest in Chrome 159 at 375px: default wrapping headings `排版本身就是结构也是层级` at 32px and `设计系统即文档` at 56px have no period, so a wrapped heading cannot paint the mark onto line 1 under the written default. The control that still omits `nowrap` continues to place the period on the first line. A heading with a manual line break plus hang CSS and `nowrap` still wraps, and the period still paints on the first line, which is why hanging is forbidden in that case. A 20px single-line hang keeps the mark after the last glyph. A 48px hang that stays on one line still overflows the 375px frame by 28.5px, and the reference already requires an edge-collision check after hanging.

### F2: Phase 9 item 9.4 could not record N/A for rendered checks that do not apply [MEDIUM] [RESOLVED]

**Location**: `skills/bs-ui-master/SKILL.md` Phase 9 HARD-GATE line 347 and item 9.4 line 372; `skills/bs-typography/SKILL.md` Step 5 lines 70-84; `evaluation/datasets/batch-1-test-prompts.json` `typo-happy` expected_behavior line 682.
**Exploit scenario**: A `bs-ui-master` session designs a settings card or docs chrome with a system font stack, which Phase 2.3 explicitly allows, and with no inline code and no Latin-in-Han. Step 5 requires each rendered item to be PASS, FAIL, N/A, or UNVERIFIED. R3 does not apply without inline code or mixed scripts. R4 does not apply without a web-font swap. Item 9.4 used to require R1-R4 to PASS or be UNVERIFIED and never allowed N/A, so the agent had to invent PASS or UNVERIFIED, or mark 9.4 FAIL.
**Root cause**: The 9.4 follow-up had imported Step 5 N/A for static checks and UNVERIFIED for rendered checks, and left rendered N/A out.
**Suggested fix**: Already applied. Item 9.4 now says rendered checks R1-R4 must PASS or N/A, or be marked UNVERIFIED with the reason no browser was available. The QA GATE now says item 9.4 may be UNVERIFIED when rendered checks could not run, or N/A when a rendered check does not apply, and it still forbids recording UNVERIFIED as PASS. `typo-happy` still expects honest N/A reporting. Residual GATE rollup wording is recorded as F5.

### F3: `typo-edge` accepted optical-centering CSS without wrap-safe conditions [LOW] [RESOLVED]

**Location**: `evaluation/datasets/batch-1-test-prompts.json` `typo-edge` expected_behavior line 689; `skills/bs-typography/references/cjk-mixed.md` section 3, lines 42-59.
**Exploit scenario**: A human runs the `typo-edge` prompt and grades the agent against expected_behavior. The heading is `设计系统即文档。`. At 56px and 375px that copy wraps to two lines after the period is dropped. The old oracle accepted drop or unconstrained optical-centering CSS, so an agent that still emitted wrap-unsafe hang CSS could satisfy the eval.
**Root cause**: The skill and CJK reference were updated after the wrap defect; the eval success criteria had stayed on the older two-option wording.
**Suggested fix**: Already applied for the unconstrained path. Expected_behavior now requires dropping the period, or hanging it only after confirming the heading stays on one line at three widths and contains no manual line break. Residual omission of `white-space: nowrap` in the oracle is recorded as F6.

### F4: Hard Rule 3 described a body measure cap without the multi-line qualifier [LOW] [RESOLVED]

**Location**: `skills/bs-typography/SKILL.md` Hard Rule 3 line 32, S2 line 74, Reference preset line 118; `skills/bs-ui-master/SKILL.md` Phase 2.4 line 178.
**Exploit scenario**: An agent follows hard-rules-first, reads that Latin body uses `max-width` between `45ch` and `65ch`, and caps a short DENSE UI description, label-like body, or other non-wrapping text because Rule 3 used to speak of body measure without a multi-line qualifier.
**Root cause**: S2 and the preset had been scoped to multi-line body while Hard Rule 3 still used an unqualified body sentence.
**Suggested fix**: Already applied. Hard Rule 3 now reads: multi-line Latin body uses `max-width` between `45ch` and `65ch`; multi-line CJK body uses `max-width: 40ic`; the cap is not applied to labels, buttons, table cells, or navigation. S2, the preset, and `bs-ui-master` 2.4 use the same multi-line body scope. The output-format sample row still shows `65ch` on a body role; that sample sits next to the multi-line preset and is not a remaining Hard Rule 3 hole.

### F5: Phase 9 GATE can still be read as whole-item N/A for 9.4 [LOW] [OPEN]

**Location**: `skills/bs-ui-master/SKILL.md` Phase 9 HARD-GATE line 347 and item 9.4 lines 370-372.
**Exploit scenario**: A system-font settings card makes R3 and R4 N/A. The GATE says item 9.4 may be N/A when a rendered check does not apply. An agent that follows only the GATE sentence can mark the whole 9.4 item N/A and skip the typeface-count checkbox plus R1 and R2, even though those checks still apply.
**Root cause**: The GATE exception is attached to item 9.4 as a whole, while item 9.4 itself requires each rendered check to PASS or be N/A. The two sentences are compatible if 9.4 is completed first, but the GATE wording is the shorter instruction.
**Suggested fix**: Restate the GATE so 9.4 is PASS when every applicable S and R check passes, N/A only for checks that do not apply, and UNVERIFIED only when rendering could not run. Keep the rule that UNVERIFIED is never recorded as PASS.

### F6: `typo-edge` still does not require `white-space: nowrap` on a kept hanging period [LOW] [OPEN]

**Location**: `evaluation/datasets/batch-1-test-prompts.json` `typo-edge` expected_behavior line 689; `skills/bs-typography/references/cjk-mixed.md` section 3, lines 45-59.
**Exploit scenario**: A human grades `typo-edge` against expected_behavior. The oracle now requires drop, or hang after one-line confirmation at three widths and no manual line break. It still does not require the skill's `white-space: nowrap` guard. An agent that hangs without `nowrap` can satisfy the oracle; a later container narrower than the three checked viewports can wrap and paint the period onto line 1, as the Chrome 159 control still does.
**Root cause**: The eval follow-up imported the one-line and no-break conditions and left the nowrap guard only in the CJK reference snippet.
**Suggested fix**: Add to `typo-edge` expected_behavior that hanging also requires `white-space: nowrap` on the heading text, matching the written snippet.

### F7: CJK checklist still omits the no-manual-break hanging condition [LOW] [OPEN]

**Location**: `skills/bs-typography/references/cjk-mixed.md` checklist line 79 versus section 3 lines 45-46.
**Exploit scenario**: An agent uses the CJK checklist as the self-review and hangs a centered heading that contains a manual line break after checking three viewport widths. Section 3 forbids that hang because `nowrap` does not stop the break; the Chrome 159 probe confirmed the period still paints on the first line.
**Root cause**: Section 3 gained the no-break condition; the checklist still says hanging is allowed after one-line confirmation at three widths.
**Suggested fix**: Restate the checklist item so hanging is allowed only when the heading has no manual line break, stays on one line at three widths, and uses the nowrap hang snippet.

### F8: `typo-loading` still names only Safari ascent and descent support [LOW] [OPEN]

**Location**: `evaluation/datasets/batch-1-test-prompts.json` `typo-loading` expected_behavior line 696; `skills/bs-typography/references/fonts-and-loading.md` section 2, line 32.
**Exploit scenario**: A human grades `typo-loading`. Expected_behavior asks the agent to declare `line-gap-override` and to note Safari's late ascent/descent support. Live MDN data also puts `line-gap-override` at Safari 27.3. An agent that follows the skill reference will mention all three overrides; an agent that follows only the oracle may omit the line-gap Safari caveat.
**Root cause**: The reference Safari caveat now names all three vertical metric descriptors; the eval oracle still names two.
**Suggested fix**: Restate `typo-loading` expected_behavior so the Safari caveat covers `ascent-override`, `descent-override`, and `line-gap-override`.

## Verdict

**Verdict**: APPROVED

The wrap-safe punctuation procedure now holds under the written default: at 375px a wrapping centered heading drops the period, so the mark can no longer be painted onto line 1, and hanging is forbidden when the heading contains a manual line break. Item 9.4 and the Phase 9 GATE now allow rendered N/A, Hard Rule 3 scopes the measure cap to multi-line body, and `typo-edge` no longer accepts unconstrained hanging CSS. Live MDN data still matches the skill's browser-support notes. The four remaining notes are low-severity wording and oracle gaps; they do not reopen a blocking QA hole or the first-line period defect. Gate 4 remains schema-only and does not change this Gate 2 verdict.
