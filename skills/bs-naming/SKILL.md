---
name: bs-naming
# tier: standard
description: Use when naming anything a reader will see before the thing itself — article titles, product names, section headings, subject lines, release names, feature labels. Covers the diagnosis of weak names, a five-minute decision procedure, four shapes that work, and a ban list. Not for naming code identifiers, database columns, or internal variables.
---

# Naming

Name the payoff, not the input. A name earns its place by telling the reader what they get, not by describing what the author did.

## Hard Constraints

These come first. If you cannot satisfy them, say so and propose a weaker but true name instead of decorating a false one.

1. **Never ship a name the body does not pay off.** If the name promises a selection, the selection must appear in the first third. A strong name on an unedited body is a lie with better grammar.
2. **Never invent a fact to make the name work.** No numbers, entities, or claims absent from the source. If the source does not support the shape, use a plainer shape.
3. **One name carries one claim or one fact.** Not two. If you have two, pick the one with consequences.
4. **Never withhold the subject to create curiosity.** No 这家公司 / 它 / 你可能不知道 / 竟然 / 重磅. A reader who cannot tell what the piece is about will not click to find out.

## The diagnosis

Weak names in Chinese tech writing share one root cause: **the name describes the article's input** (what a source published, what a company launched, what a person said) instead of **the reader's output** (what they know or can do afterwards).

Symptoms, each with a test:

| Pattern | Example | Why it fails |
| --- | --- | --- |
| Number-stacking | 70 条技巧、9 个场景 | Counts measure the source's size, which is the reader's cost, not their benefit. Two counts side by side still rank nothing. |
| Tautological predicate | 整理成了一份清单 | Restates the article's format. Delete it and nothing is lost. |
| Source-voice | Google 把……整理成了 | The subject is the source, the verb is the source's action, the reader appears nowhere. |
| Vague trend predicate | 成为 AI 竞争焦点 | 焦点/趋势/拐点/新阶段 can never be wrong, so they say nothing. |
| Clause-stacking | A，B 还要 C | Facts joined with no ranking. 能力加强 is true of every release. |
| Quote-mark crutch | 「中杯模型」 | The reader must decode a coinage, and it clutters a phone screen. |
| Mood plus denial | 2026 很糟心，但没有「灰头土脸」 | Gives an attitude plus a rebuttal of a charge the reader never heard. |
| Filler timestamp | 2026 年的 AI 用法 | Signals freshness without adding a fact. |

**The interchangeability test.** Swap the subject for its closest competitor. If the name still reads as plausible news, the predicate is not specific to this story.

## What a name must do

In priority order. When two conflict, the higher wins.

1. Be paid off in the first third of the body. Non-negotiable.
2. Carry one claim or one fact the reader did not have.
3. Name the subject the way readers search for it.
4. Make sense from the first line alone on a phone.
5. Create tension or surprise. *Droppable.*
6. Show wit or voice. *Droppable first, never at the cost of 2–4.*

Also droppable on purpose: completeness, scope counts (move them to the summary), and tension when the fact is big enough alone.

## Decision procedure

<HARD-GATE label="payoff-check">
Before drafting any name, answer one question in writing: **what did this piece choose?**

A name that promises a selection, a verdict, or a fact can only be honest if the body
delivers it. If the answer is "nothing, it relays the source", the piece is a translation
and the only honest name is the Plain Label fallback. Do not proceed to the shapes below
until this question has an answer.
</HARD-GATE>

Five minutes, eight steps. Every step has a fail condition, not an aspiration.

**1. Classify the piece.** Exactly one: News / Curation / Analysis / Interview. If two fit, pick whichever job the first third of the body does.

**2. Write the takeaway.** Fill in 「读完你会知道/能做到：____」 in 25 characters or fewer.
- *Fail if* the blank contains 整理/盘点/汇总/解读/梳理/一文.
- *Fail if* for anything but News the blank is just "source + source's action".
- *On fail*: add the selection or judgment to the body, or use Plain Label. Do not decorate an empty body.

**3. Pick the subject.** The noun a reader would type into search, spelled as they would type it.
- *Fail if* the subject is a credential with no name (创造者、前员工、大佬).

**4. Pick the verb.** An action in the world, or a judgment.
- *Fail if* it is a format verb (整理成/盘点/汇总/看懂).
- *Fail if* it is a trend noun (成为焦点/迎来拐点/进入新阶段).

**5. Choose a shape** from the section below. If its "wrong when" applies, take the next-best shape. Check the last five published names: if this shape already appears twice, choose another, so no shape becomes the next reflex.

**6. Draft three candidates and run the mechanical checks.** Any failure means rewrite, not debate.
- Length: 24 units or fewer (each CJK character, Latin word, or number counts as 1). Subject and verb inside the first 12 units. Calibrate these two numbers once with the phone test.
- At most one number. Exception: a contrast pair where the second number is what the reader actually spends.
- At most one separator: one comma *or* one colon.
- No 「」, no ！, no ？.
- No acronym the reader would not search for.
- Nothing from the ban list.

**7. Interchangeability test** (News, Analysis, Interview only). Swap in the closest competitor. If still plausible, add the one fact that distinguishes this story.

**8. Payoff test.** Point to the paragraph that pays off the name.
- *Fail if* it is not in the first third. Move the paragraph up or change the name.
- *For Curation*: the selected items must be visible on the first screen. This replaces step 7.

**Fallback — Plain Label.** When step 2 fails and the body cannot change: 「{entity}{noun phrase}」, no adjectives, no numbers. Boring and honest beats clever and empty.

## Four shapes

### A. Verdict — for Analysis
Template: 「{对象}{从 A 变成 B}」 or 「{实体}{事实}，{后果}」
Example: 「「中杯模型」，成为 AI 竞争焦点」 → 「AI 厂商的主战场，从最强模型移到中档模型」
The same claim, but now with a direction the reader can disagree with.
*Wrong when* the evidence is one launch (one data point is not a shift), or the verdict is already consensus.

### B. Single Fact — for News
Template: 「{实体}{动词}{最有后果的一个事实}」, nothing after it.
Example: 「DeepSeek 模型上新，能力加强还要用国产卡做 RSI」 → 「DeepSeek 新模型用上了国产卡」
*Wrong when* the fact is already widely reported; then our value is analysis, so use Verdict.

### C. Filter — for Curation
Template: 「{来源}的{材料}，先{动作}这 {M} 条」, or single-item 「{来源}的{材料}里，最该先{动作}的一条：{规则}」
Example: 「把活派给 Claude：Claude Code 创造者的十二条工作法」 → 「Claude Code 作者的 12 条工作法，先学这 3 条」
*Wrong when* the source has 5 items or fewer (filtering is fake), or we have not actually tried the items (the selection is a pose). Use Plain Label instead.
*Mandatory*: the M items must be named and justified on the first screen.

### D. Attributed Claim — for Interview
Template: 「{人名}：{一句含事实或可检验判断的话}」
Example: 「余凯：2026 很糟心，但地平线没有「灰头土脸」」 → 「余凯：2026 年很难，地平线靠{X}扛住了」
*Wrong when* readers would not search the speaker's name, or the only quotable line is mood, slogan, or denial. Then the honest name is 「{公司}{人名}谈 {主题}」.

## Hard bans

- **Format predicates**: 整理成 / 盘点 / 汇总 / 一文读懂 / 全解析 / 清单. Restates the format.
- **Two side-by-side counts**: 「70 条技巧、9 个场景」. Measures volume, ranks nothing.
- **Counts or a slogan left of a colon**: wastes the first line on decoration.
- **「」 for emphasis or a coinage**: the reader must decode it; translate instead.
- **Trend nouns with no direction**: 成为焦点 / 迎来拐点 / 进入新阶段 / 新范式. Cannot be wrong, so say nothing.
- **Generic improvement claims**: 能力加强 / 性能提升 / 全面升级 on their own. True of every release.
- **Two facts joined by 还/又/同时/更**: no ranking. Pick one.
- **Denying a charge the reader has not heard**: 「没有…」/「并非…」 plants the accusation while refuting it.
- **Credential with no name and no claim**: 「XX 创造者的 N 条」. Borrowed authority.
- **Withheld-noun hooks**: 这家公司 / 它 / 你可能不知道 / 竟然 / 重磅 / 炸裂.
- **Rhetorical questions whose answer is "no" or "it depends"**.
- **A year as filler**: keep it only if the year is the fact.
- **Acronyms outside the reader's search vocabulary**.
- **！ and emoji**: they read as hype.

## Cheap tests, under two minutes

1. **Delete test (15 s).** Strike each phrase in turn. If no information is lost, cut it for real.
2. **Interchangeability test (15 s).** Swap the subject for its competitor.
3. **Phone test (30 s).** Send the name to yourself and read only the first line. Does it say who did what? Use it once to calibrate the length numbers.
4. **Bare-forward test (20 s).** Paste the name alone into a chat, no cover image, no account name. Would a colleague know what it is and whether it is for them?
5. **Search test (20 s).** Type the subject into search and watch the autocomplete. Use that spelling. If it does not autocomplete, do not lead with it.
6. **「所以呢？」 test (10 s).** Say it to someone. 「所以呢？」 means no claim. 「真的？怎么做到的？」 means it works. 「啥是 X？」 means jargon.

## Worked example

Original: 「70 条技巧、9 个场景：Google 把 2026 年的 AI 用法整理成了一份清单」

Five bans at once: side-by-side counts, counts left of a colon, tautological predicate, source-voice, year filler.

| Candidate | Shape | Verdict |
| --- | --- | --- |
| Google 的 70 条 AI 用法，先试这 5 条 | Filter | **Ship** |
| Google 官方 AI 使用指南，按工作场景拆解 | Plain Label | Fallback |
| Google 的 AI 使用指南里，最该先试的一条：{规则} | Filter, single | High ceiling, needs one rule strong enough |

**Why ship the first.** One searchable name, one claim ("start here"), and a contrast pair that turns 70 (the cost) into 5 (what is actually spent). Fifteen units, subject and verb on the first line.

**The real fix is in the body.** That name is only true if the body opens with the five items, each with a reason. If the body still walks through all 70, add the selection first. **A weak name is often the symptom of an article that made no choices.**
