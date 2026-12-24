# Anti-AI Prose Corpus (First-Order & Second-Order Slop)

Load this reference during **Mode B: AI-Draft De-Slop**, **Hybrid Mode** (for synthetic scaffolding), or whenever a user reports AI/machine flavor in Chinese, English, or bilingual prose.

> **Core rule:** Never treat this as a mechanical find-and-replace blacklist. Ask what job a phrase is doing. If it only performs authority, depth, emotion, or forced relatability, remove the framing and preserve the source claim. Use only details supplied by the author. Flag any missing mechanism or evidence. If literal domain usage or an authentic human voice justifies it (e.g., `看货` in a physical goods QC checklist, or `小心生产库锁表` in an ops runbook), keep it.

## 1. First-Order AI Slop (Over-Polished / Corporate / Formulaic)

| Category | Chinese / English Tells | Why It Fails | Rewrite Direction |
|---|---|---|---|
| **Mechanical contrast frames** | `不是 A，而是 B` / `不只是 A，更是 B` / `不在 A，而在 B` / `既不是…也不是…而是…` / "Not just X, but Y" | Simulates analytical depth even when the distinction is weak or redundant | State the main claim directly; explain the causal difference plainly |
| **Depth-signaling posture** | `本质上` / `底层逻辑` / `范式转移` / `核心在于` / "At its core" / "Fundamentally" | Announces depth before proving it | Delete the posture phrase and describe the concrete mechanism |
| **Coined pseudo-concepts & listicle bait** | `人守两端，警惕「验货悖论」` / `硬交付物` / `（6 条带走）` / `认知护城河` | Stamps a glossy invented label or self-media hook onto an ordinary idea | Name the concrete artifact, workflow step, or failure mode plainly |
| **Corporate vapor** | `赋能` / `打通` / `闭环` / `抓手` / `场景化落地` / "leverage synergies" / "unlock value" | Hides who does what and what actually changes | Replace with concrete actors, actions, and measurable results |
| **Template transitions & uniform blocks** | `值得注意的是` / `综上所述` / `这意味着` / every paragraph 3–4 sentences of identical length | Exposes a generated outline; creates synthetic smoothness | Follow the actual logic; vary paragraph length deliberately (including 1-sentence paragraphs) |
| **Over-used em-dashes & glosses** | >1–2 `——` per ~800–1,000 Chinese chars; formal textbook glosses like `大语言模型（LLM，Large Language Model）` in general essays | Performs dramatic pause or academic rigor in general reading | Replace extra `——` with periods or commas; introduce terms naturally in flow |

## 2. Second-Order AI Slop (Over-Corrected Folksy / Chatty / Strained Workarounds)

**Why this happens:** When pushed too hard to "cut AI jargon and speak plainly," models over-correct in three ways: (1) **faux-streetwise slang** or **LinkedIn broetry**, (2) **excessive colloquialism** that erodes technical rationality (`翻车`, `折腾`, `丢给`, `洗一轮牌`), or (3) **strained euphemisms and vague AI softness** coined to dodge banned words (`案头整理`, `具体事`, `什么能留下来`).

| Category | Chinese Tells | English Tells | Why It Fails | Rewrite Direction |
|---|---|---|---|---|
| **Forced folksy / chatty drift** | `把活交给…` / `看货` / `职场大实话` / `装进自己口袋` / `心里不慌` / excessive chatty slang (`翻车` / `折腾` / `洗一轮牌` / `丢给`) in analytical prose | "Here's the brutal truth:" / "Let's be real." / "Hot take:" / "Read that again." / "Full stop." | Performs relatability or toughness; degrades technical-rational register | Match the domain's real register — calm, accurate written prose for tech/analysis |
| **Strained workarounds & vague AI sentiment** | `案头整理` (evasive substitute for 信息传递与协调中间层) / `具体事` (unnatural collocation) / `什么能留下来` (vague sentimental cliché) | Vague soft-aphorism headings ("What Really Stays", "Small Concrete Things to Start") | Sounds cramped or artificially "human"; trades precision for awkwardness | Use exact, idiomatic written concepts (`信息流转与协调岗位`, `不易折旧的能力`, `阶段性调整`) |
| **Preachy warning & aphoristic headings** | `小心自己不会看货了` / `别把安全感押在某个工具上` / `警惕「验货悖论」` / `什么才能跟人走` | "Stop Doing X. Start Doing Y." / "The Hard Truth About X" | Talks down to the reader like a coach | State the mechanism, tension, or concrete question calmly |
| **Symmetric fabricated parables & triplet closings** | Invented "Person A lazy vs. Person B wise" foil stories + explicit moral; uplifting 3-noun closings (`X、Y 和 Z，AI 替不了也拿不走`) | Fabricated "Dev A vs. Dev B" fables; "Tools evolve, but curiosity, grit, and trust endure." | Reads like a textbook fable or motivational plaque | Use real cited cases or direct mechanism analysis; close on a grounded observation |

## 3. Illustrative edits

These examples show how to preserve the original meaning. Ask for context if a subject, date, or cause is missing.

| Flagged Expression | Failure Class | Clean Rewrite |
|---|---|---|
| `人守两端，警惕「验货悖论」` | First-order coined concept + preachy warning | Ask what the two ends are and which inspection problem the heading describes |
| `什么才能跟人走` | Mentor-tone aphoristic heading | Ask what the author means by “跟人走” before naming a subject |
| `硬交付物` | Coined pseudo-professional jargon | Use the stated output name or ask which deliverable the author means |
| `（6 条带走）` | Self-media listicle takeaway tag | Delete the tag; let the content carry its own weight |
| `把活交给 AI 之后，小心自己不会看货了` | Second-order folksy metaphor mismatch + `小心…` warning heading | `把工作交给 AI 后，如何保持判断力` |
| `别把安全感押在某个工具上` | `别把…押在…上` preachy mentor heading | `过度依赖单一工具的风险` |
| `最先承压的，是中间层的案头整理` | Strained workaround (`案头整理` obscures the actual mechanism) | `中间层的资料整理工作最先承压` |
| `工具半年一换，什么能留下来` | Vague AI sentimental phrasing (`留下来`) | `工具半年一换，什么能长期保留` |
| `今年就能动手的几件具体事` | Unnatural colloquial collocation (`具体事`) | `今年可以着手的几件事` |
| `本刊分析` / `本刊依据原文自绘` | Stiff legacy-media self-reference (`本刊`) in modern blogs/columns | Keep publication credit when accurate. Otherwise ask who produced the analysis or figure before changing the attribution |
| `说白了，这次故障本质上就是告警闭环没打通` | Second-order filler (`说白了`) + first-order vapor (`本质上`/`闭环`/`打通`) | Copy — `这次故障是告警处理流程不完整造成的。`<br>Separate editor’s note (omit for copy-only output) — `哪个环节出了问题？` |
| `Here's the brutal truth: most teams aren't failing at AI — they're failing at mindset. Read that again.` | English second-order broetry + contrast frame + mic-drop | `Most teams struggle with how they think about AI.` |

**Literal / valid exceptions (do NOT flag mechanically):**
- `采购员现场看货时需核对批次号` — literal physical goods inspection, accurate domain wording.
- `### 小心：主库大表 DDL 可能触发锁表` — operational safety warning in an engineering runbook, not a preachy essay headline.

## 4. De-Slop Calibration Principle: Proportionality (适度)

**Moderation matters more than aggressive rule enforcement.**

- Too stiff / corporate / jargon-heavy → **first-order AI slop**.
- Too folksy / chatty / preachy, or cramped into unnatural workarounds (`案头整理`, `具体事`, `什么能留下来`) → **over-correction slop**.
- Calibrate to the **section's real register**: for technology and business analysis, aim for **technical rationality** — clear, precise, proportionate written prose that keeps exact conceptual vocabulary without either pretentious jargon or loose conversational slang.
