---
name: bs-naming
# tier: standard
description: Use when naming anything a reader will see before the thing itself — article titles, product names, section headings, subject lines. Covers what separates a name that carries information from one that only sounds like it does, a procedure with kill tests, and the constructions that actually work in Chinese tech writing. Not for code identifiers, database columns, or internal variables.
---

# Naming

A name earns its place by being **accurate and specific**, not by being clever. The failure mode this skill exists to prevent is the confident-sounding name that carries no information.

## The two failures

**Failure 1: describing the container.** Who published, how many items, what genre, what the reader will get. This is metadata. It reads as informative and says nothing a practitioner did not already assume.

> 「70 条技巧、9 个场景：Google 把 2026 年的 AI 用法整理成了一份清单」
> 70 is a count, 9 is a count, and 整理成了一份清单 restates the format.

**Failure 2: manufacturing tension the content does not have.** Withheld nouns, imperatives aimed at the reader, a number the writer chose.

> 「Google 的 70 条 AI 用法，先试这 5 条」
> Why 5? Nothing in the world fixes it. 这 points at content that is not in the name. 先试 tells the reader what to do, which is not the publication's job.

Both failures share a root: **the name is about the container, or about the writer, rather than about the thing named.**

## What a name must do

In priority order:

1. **Be accurate.** If the name says Gemini, the content is Gemini. If it says 官方, the source is official.
2. **Carry one specific thing.** A finding, a measurement, a contrast, or a precise classification.
3. **Name the subject the way readers search for it.** `Gemini` beats `Google` when the content is Gemini features.
4. **Survive being read alone**, with no cover image and no account name.
5. **Create tension.** *Optional, and only if the content has it.*
6. **Show wit.** *Droppable first, never at the cost of 1–4.*

**Tension is not a requirement.** A precise classification with a clear authority marker is a good name. 「2026年度Gemini使用技巧官方合辑」 has no tension and works, because every word is accurate and load-bearing.

## The distinction that matters

Not "input versus output". **Metadata versus finding.**

| Metadata | Finding |
| --- | --- |
| who published, how many items, what genre, what you will get | what is true about the world |
| 「70 条技巧、9 个场景」 | 「过得了 DRC，装不进外壳」 |
| 「先试这 5 条」 | 「它先沉默了九天」 |

Metadata is not automatically wrong. It is wrong when it is *all* there is. 「2026年度Gemini使用技巧官方合辑」 is metadata, and it is honest, because the article really is a compilation and the reader needs to know that. What makes it work is that each word is checkable.

The test: **could a reader act differently or think differently after reading the name?** If the name only tells them the thing exists, it is a label. Labels are acceptable when the thing is what the reader wants. They are not acceptable when the name pretends to be more.

## Procedure

<HARD-GATE label="name-the-thing">
Before writing any name, finish this sentence in one line: **「这是一篇______。」**

If the blank is a classification ("Google 官方的 Gemini 技巧合辑"), the name will be a precise
label and must say exactly that. If the blank is a finding ("通过 DRC 不代表装得进外壳"),
the name carries the finding.

Do not proceed until the sentence is written down. The two failure modes this skill prevents
both come from skipping this step: naming the container when there is no finding, and
inventing a finding when the piece is only a compilation.
</HARD-GATE>

**1. Say what the piece is, in one sentence.** "This is Google's official 2026 compilation of Gemini tips." or "This shows that passing DRC does not mean a board fits."

- If the sentence is a classification, the name is a classification.
- If the sentence is a finding, the name carries the finding.
- Do not upgrade a classification into a finding. That is where 太巧 comes from.

**2. Pick the most precise subject available.** Product name over company name. Benchmark name over "a test". 具体型号 over 该模型.

**3. Choose a construction** from the section below, matched to the shape of what you are naming.

**4. Run the kill tests.**

- **Press-release test.** Could you write this name from the announcement alone, without reading the piece? If yes, it is metadata and must be either accepted as a label or replaced with a finding.
- **Pointing test.** Does any word point at content not in the name (这, 这些, 一个原因, 以下)? Cut it or spell it out.
- **Reader-as-subject test.** Is the reader being told to do something? For a publication, that is the wrong role. Rewrite with the world as the subject.
- **Number test.** Is the number measuring, or counting? Did it come from the world or from you? Does the name survive replacing it with 若干?
- **Delete test.** Remove each phrase in turn. If nothing is lost, the phrase was padding.

**5. Check length on a phone.** 24 units or fewer, subject and verb inside the first 12. This is tidy-up, not a decision.

## Constructions that work

### A. Precise classification
「{时间范围}{主体}{内容类型}{权威标记}」
Example: 「2026年度Gemini使用技巧官方合辑」
Works when the piece genuinely is a compilation, a report, or a reference, and the authority is real.
*Wrong when* the classification is vague (「AI 那些事」) or the authority marker is inflated.

### B. Contrast pair
「{通过 X}，{失败于 Y}」
Example: 「过得了 DRC，装不进外壳」
The gap between the two halves *is* the finding. Both halves must be checkable events.
*Wrong when* the two halves do not actually conflict, or one is not verifiable.

### C. Label plus anomaly
「{论点压缩成的名词}：{异常事件}」
Example: 「认知病毒：当模型被要求创立一个宗教，它先沉默了九天」
The right half must be something nobody would predict.
*Wrong when* the right half is a normal outcome, or the left label is a coinage the reader must decode.

### D. Actor and measurement
「{主体}{测量动词}{被测的量}」
Example: 「PrimePCB 量出智能体离设计闭合还有多远」
Someone did something and the name says what they found.
*Wrong when* the actor is the publication, or the measurement is the writer's opinion.

### E. Attributed claim
「{人名}：{一句含事实或可检验判断的话}」
Example: 「余凯：2026 很糟心，但地平线没有「灰头土脸」」
*Wrong when* readers would not search the name, or the only quotable line is mood or denial.

## Hard bans

Each of these is a symptom of the same disease: the name is about the container or the writer.

- **Format predicates**: 整理成 / 盘点 / 汇总 / 一文读懂 / 全解析. Restates the format.
- **Two side-by-side counts**: 「70 条技巧、9 个场景」. Counts volume, ranks nothing.
- **Counts or a slogan left of a colon**: wastes the first line on decoration.
- **A number the writer chose**: 「先试这 5 条」. Nothing in the world fixes it.
- **Withheld nouns**: 这 N 条 / 这家公司 / 它 / 一个原因. Points at content that is not there.
- **Imperatives aimed at the reader**: 先试 / 一定要看 / 收藏这篇. Wrong role for a publication.
- **Trend nouns with no direction**: 成为焦点 / 迎来拐点 / 进入新阶段. Cannot be wrong, so say nothing.
- **Generic improvement claims**: 能力加强 / 性能提升 / 全面升级. True of every release.
- **Two facts joined by 还/又/同时**: no ranking. Pick one.
- **Denying a charge the reader has not heard**: plants the accusation while refuting it.
- **Credential with no name and no claim**: 「XX 创造者的 N 条」. Borrowed authority.
- **A year as filler**: keep it only if the year is the fact.
- **Acronyms outside the reader's search vocabulary**.
- **！ and emoji**.

## Cheap tests

1. **Delete test (15 s).** Strike each phrase. If nothing is lost, cut it.
2. **Press-release test (15 s).** Write the name from the announcement only. If it works, you have written metadata. Decide whether that is enough.
3. **Bare-forward test (20 s).** Paste the name alone into a chat. Would a colleague know what it is and whether it is for them?
4. **Search test (20 s).** Type the subject into search and watch the autocomplete. Use that spelling.
5. **「所以呢？」 test (10 s).** Say it aloud. 「所以呢？」 means no information. 「真的？怎么做到的？」 means it works. 「啥是 X？」 means jargon.

## Worked example

The article is Google's official 2026 compilation of 70 Gemini tips, all of which live inside Google's own products.

| Candidate | Diagnosis |
| --- | --- |
| 70 条技巧、9 个场景：Google 把 2026 年的 AI 用法整理成了一份清单 | Two counts plus a format predicate. Metadata only. |
| Google 的 70 条 AI 用法，先试这 5 条 | Manufactured tension: 5 is the writer's choice, 这 points at nothing, 先试 instructs the reader. |
| **2026年度Gemini使用技巧官方合辑** | Accurate classification. Every word checkable. `Gemini` is the search term, `官方` is true, `合辑` is what it is. **Ship this.** |
| 70 条 AI 用法，没有一条要你离开 Google | A real finding, verified in the article. Works *if* the piece argues it. Fails the accuracy test if the piece is only a translation. |

**Why the third wins.** The article is a compilation. A compilation's honest name is a precise label, not a manufactured finding. Adding "先试这 5 条" invents a selection the reader did not ask for and cannot verify. The label tells them exactly what they are getting and lets them decide.

**The general lesson.** Do not upgrade a classification into a finding to make the name sound sharper. A precise label beats a fake finding.
