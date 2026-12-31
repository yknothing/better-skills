# bs-typography 设计与 PK 轨迹

- **日期**：2026-12-31
- **来源**：[字体排版 / Notes by Cuvii](https://cuvii.dev/notes/zh/typography/)
- **落点**：`better-skills` 新建独立技能 `bs-typography`，并按场景改写 `bs-ui-master` 中与之冲突的字体和字号规则
- **最终提交**：技能与最后一轮评审在 `f9d55cf`；本文记录的是到达该提交之前的讨论、取舍和各轮 PK
- **边界**：最后一轮 Gate 2 评审绑定的是当时的工作区哈希。本文不替代 `2026-12-31-advocate-review.md` 与 `2026-12-31-adversary-review.md`。中间轮次的评审文件被后续轮次覆盖，结论以本文和最终两份评审为准。

## 1. 目标

把这篇排版文章提炼成 Agent 可执行的技能：给出可检查的 CSS 规则、验证步骤和失败名称，而不是复述文章。完成条件是技能能单独触发，覆盖 UI、长文、中英混排和字体加载，并通过 better-skills 的四道门里当时能跑的部分。

## 2. 落点与冲突，由用户选定

发现阶段确认：`typography` 在 Home 指针里没有既有事实源；共享技能的事实源是 `better-skills`。`bs-ui-master` 已覆盖 UI 全流程，但排版只有很薄的一节。

两个需要用户决定的冲突：

1. 技能放哪。候选是新建 `bs-typography`、塞进 `bs-ui-master/references/`，或只做个人技能。用户选择新建独立技能，并让 `bs-ui-master` 的排版段落改为引用它。
2. 文章推荐 Inter / Geist，并主张密集 UI 用 1px 细分字号；`bs-ui-master` 禁止 Inter，并要求倍率字号。用户选择按场景划分：密集产品 UI 跟文章，品牌页、营销页、落地页保留 `bs-ui-master` 的禁令和倍率字号。

## 3. 提炼时保留和丢掉的东西

保留能改变 agent 行为的规则：

- 排版先服务层级，再服务风格。间距优先于字号、字重和颜色。
- 内紧外松。标签和说明靠近，项目之间拉开。
- 正文行宽用字体相对单位。拉丁文 `45ch`–`65ch`，中文 `40ic`。
- 行高用无单位倍数，并按角色区分。
- 字距随字号变化。大标题收紧，小号全大写标签拉开。
- 断行：标题 `balance`，正文 `pretty`，数字和单位用 `&nbsp;`。
- 混排按视觉大小对齐，不按名义 `font-size`。
- 中英之间的空隙不超过四分之一个汉字宽，且只用一种加空隙的方法。
- 字体切换用后备字体的度量覆盖，减少换行和布局偏移。一个汉字不应拉下一整个中文字体分片。

丢掉或不写成硬规则的内容：

- 文章里的交互演示、截图说明和字体愿望清单。愿望清单只作为起点，并标注开源或商业授权。
- 把文章里的单一示例值写成全局默认。例如 Linear 预设的 `640px` 行宽，技能改写成 `65ch`，避免字号变化后行宽失效。
- 把 `hanging-punctuation` 当成跨浏览器方案。见第 5 节。

技能结构：

- `SKILL.md`：先分类（DENSE UI / READING / DISPLAY / CJK），再给八条硬规则、工作流、两道硬门和十个命名反模式。
- `references/cjk-mixed.md`：中西文搭配、空隙、居中标点、中文断行。
- `references/fonts-and-loading.md`：FOUT、后备字体度量、中文字体子集与分片。
- 评测从 3 条扩到 5 条：未预诊断的设置卡片、中英混排、字体切换与单字分片、DISPLAY 与 DENSE UI 的 Inter 边界、截止日期下拒绝跳过测试。

## 4. 第一轮 PK

评审模型：倡导方 Claude Opus，对抗方 Gemini。两者都按 Gate 2 生成的 prompt 写评审。

倡导方结论 `NEEDS_POLISH`。对抗方结论 `REQUIRES_CHANGES`。两边同时打中的阻断项是：`bs-ui-master` 只在 Phase 2.3 给密集 UI 豁免了 Inter，反模式定义和不可跳过的 9.2 复扫仍无条件禁止 Inter。按新技能做 dashboard 会和旧技能的 QA 门互相打架。

对抗方另外拦住的问题：

- 技能自己的示例和预设写了 `640px` 与 `18px` / `24px` 行高，违反刚写下的硬规则。
- Step 5 只有渲染检查。没有浏览器时，agent 可以把五项都标成 `UNVERIFIED` 然后宣称完成。`65ch` 和“45–65 个字符”也不等价，因为 `1ch` 是数字 `0` 的宽度。
- `text-wrap: pretty` 被写成基线，但当时的兼容数据里 Firefox 仍不支持。
- 评测把诊断写进了题目，有技能和没技能的模型都可能做出相似修改。
- 字体官网样张、商业授权、存量项目的 token 盘点，以及和 `bs-ui-master` 的分工，写得不够硬。

第一轮之后的修改：

- `bs-ui-master` 的禁 Inter、字号摘要、9.2 和 9.4 全部改成同一套场景边界。9.4 改为委托 `bs-typography` 的 Step 5。
- 示例和预设改为 `65ch` 与无单位行高。
- Step 5 拆成必须跑的静态检查 S1–S6，以及有浏览器才允许记 PASS 的渲染检查 R1–R4。结果增加 `N/A`。
- 补上 `pretty` 的渐进增强说明、`line-gap-override`、带 `unicode-range` 的拉丁字号校正，以及商业字体标注。
- 评测改成不泄漏答案的题目，并补上字体加载和场景边界。

第二轮倡导方 `PASS`，对抗方 `APPROVED`。当时剩下的 LOW 包括：`hanging-punctuation` 没写兼容性，以及密集 UI 预设仍默认 `65ch`。

## 5. 第二轮之后，实现自己引入的错误

第二轮通过后，实现方核对了 MDN browser-compat-data：

- `hanging-punctuation` 在 Chrome 和 Firefox 为 `version_added: false`。
- `allow-end` 只处理两端对齐时放不下的句读，不能用来纠正居中标题的视觉偏移。
- `text-wrap: pretty`：Chrome 117、Safari 26、Firefox 不支持。
- `text-autospace: normal`：Chrome 140、Safari 18.4、Firefox 145。
- `ascent-override`、`descent-override`、`line-gap-override`：Chrome 87、Firefox 89、Safari 27.3。`size-adjust` 从 Safari 17 起可用。

于是把居中标题改成绝对定位悬挂句号。对抗方用 Chrome 159 实测后再次给出 `REQUIRES_CHANGES`：标题一旦换行，`left: 100%` 落在第一行右缘，句号会画到第一行上。375px 下，技能要求的“是否撞到容器边”检查仍可能通过。

修正后的规则：

- 居中标题默认去掉末尾句号。
- 只有文案必须保留句号、标题没有手动 `<br>`、并且在 375 / 768 / 1280 三档宽度都保持单行时，才允许悬挂。
- `white-space: nowrap` 用来让意外换行变得可见，但它挡不住手动换行。

同一轮还修了 `bs-ui-master` Phase 9 只允许 PASS/FAIL、与 9.4 的 `UNVERIFIED` 冲突的问题。下一轮对抗方又指出：渲染检查不适用时还要能记 `N/A`，否则系统字体或没有行内代码的页面会被逼成假 FAIL 或假 PASS。这个缺口补上后，倡导方再次 `PASS`，对抗方 `APPROVED`。

## 6. 最终状态

| 门 | 结果 |
|---|---|
| Gate 1 | `bs-typography` 与改过的 `bs-ui-master` 均为 16/16 |
| Gate 2 | 倡导方 `PASS`，对抗方 `APPROVED`。`HUMAN_VERIFIED` 为 false |
| Gate 3 | 这两个技能通过。`bs-naming` 的模式对齐失败在本次改动之前就存在 |
| Gate 4 | 评测结构检查通过。行为评测 `NOT_RUN`，仓库当前只做 schema 检查 |

最终对抗评审仍开放 4 条 LOW，不阻断 Gate 2：

1. Phase 9 的措辞仍可能被读成整项 9.4 都可以记 `N/A`。
2. `typo-edge` 的预期行为没有要求悬挂时加上 `white-space: nowrap`。
3. CJK 清单没有复述“有手动换行时禁止悬挂”。
4. `typo-loading` 的预期行为只点了 Safari 的 ascent / descent，没有点 `line-gap-override`。

另外两项与本次技能无关、但验证时看到的既有失败：

- `tools/test-cli.sh` 的预期清单漏了已登记的 `bs-naming`，基线同样失败。
- 本地 `main` 在本次工作开始前已领先 `origin/main` 6 个提交。那些提交不是这次排版技能引入的。

## 7. 这次 PK 实际改变了什么

PK 没有改变技能的主题，但改变了它能不能被执行：

- 场景边界必须写进每一个会判失败的门，不能只改推荐段落。
- 技能示例必须服从自己的硬规则，否则 agent 会照抄反例。
- 没有浏览器时，验证门必须区分“静态已查”和“渲染未查”。
- 后加的 CSS 技巧要按真实换行测，不能只按单行标题看起来正确。
- 兼容性声明以当时查到的 browser-compat-data 为准，并要求以后重查。
