<!-- Parent skill: skills/bs-typography/SKILL.md -->
<!-- Open this file when: the text contains Chinese or Japanese, or mixes Han with Latin letters and digits -->

# CJK and Han–Latin Mixed Text

> **Parent skill**: [../SKILL.md](../SKILL.md)
> **Applies to**: class CJK / MIXED, in addition to the region's main class.

Han and Latin glyphs share the same em square but fill it differently. Two independently designed fonts at the same `font-size` rarely match: the Latin often looks smaller, sits lower, or reads heavier. Mixed text also breaks lines differently. Han can break between almost any two characters, so words get split at line ends.

## 1. Font pairing

- A CJK font ships its own Latin glyphs. Either use them as-is, or put a dedicated Latin font **first** in the stack (`font-family: Inter, "Source Han Sans SC", sans-serif`) so Latin and digits come from it.
- When pairing a separate Latin font, compare at the real size. If the Latin looks small, scale it up with `size-adjust` on a `@font-face` scoped by `unicode-range` so only Latin/digit code points are affected. If the enlarged Latin looks heavy, step its weight down:

```css
@font-face {
  font-family: "Latin For CJK";
  src: local("Inter"), url("/fonts/inter-var.woff2") format("woff2");
  unicode-range: U+0020-007E, U+00A0-00FF; /* Basic Latin + Latin-1 */
  size-adjust: 105%;                       /* tune by eye against the Han font */
}
body { font-family: "Latin For CJK", "Source Han Sans SC", sans-serif; }
```

- Reference designs: Source Han Serif enlarges its built-in Latin. Apple's SF Pro SC shrinks the Han slightly. Both close the same gap from opposite ends.

## 2. Han–Latin spacing

Leave a small gap between Han and Latin/digits: 「已导出 3 个 PNG 文件」. Per W3C clreq, the gap should not exceed **¼ em** (Japanese calls the same convention 四分アキ).

| Method | Pros | Cons |
|--------|------|------|
| Type a half-width space in the copy | Works in every browser; what Apple's Chinese site does | Width depends on the font and is sometimes too wide; the space is part of the copy and gets copied; easy to miss one |
| CSS `text-autospace: normal` | No change to copy; consistent | Not on by default; per the source, supported from Chrome 140, Safari 18.4, Firefox 145 — verify current support and keep a fallback in mind |

Pick one method per product and apply it consistently. Do not mix typed spaces with `text-autospace` on the same text, or the gap doubles.

## 3. Punctuation and centering

A full-width period or comma occupies one Han width but its ink sits in the left part, so the right side is mostly empty. In a **centered** heading that ends with 「。」, the line looks shifted left.

Default for centered headings: drop the trailing period. That keeps the visual center correct even if the heading wraps, and it does not depend on browser-specific CSS.

Only if the copy must keep the period, the heading has no `<br>`, and the heading stays on **one line** at 375px, 768px, and 1280px, may you take the mark out of the centering width. `white-space: nowrap` does not stop a manual `<br>`.

```html
<h1 class="centered-heading">
  <span class="heading-text">排版本身就是结构<span class="trailing-punct">。</span></span>
</h1>
```

```css
.centered-heading { text-align: center; }
.heading-text { position: relative; white-space: nowrap; }
.trailing-punct { position: absolute; left: 100%; top: 0; }
```

`left: 100%` is the right edge of the inline box. If the heading wraps, that edge belongs to the first line, so the period paints onto the first line. `white-space: nowrap` makes the wrap fail visibly instead of silently. If the heading can wrap, drop the period. After hanging, check that the mark does not collide with the container edge; on a narrow screen a large heading can overflow even when it stays on one line.

Do not use `hanging-punctuation` for this. Per MDN browser-compat-data it is unsupported in Chrome and Firefox, and `allow-end` only hangs a stop that does not otherwise fit before justification.

## 4. Line breaking

- Measure: `max-width: 40ic` for Han body text.
- To keep a word together at line end: `white-space: nowrap` on that word (wrap it in a `<span>`).
- **Only for fixed copy.** Review at wide, medium, and narrow widths, front to back. Each `nowrap` moves later breaks; after adding one, re-check the following lines. Some later guards become unnecessary because the reflow already keeps the word together. Remove those.
- Lists, user input, CMS content: no per-word `nowrap`. On narrow screens, too many guards leave large holes at line ends. Use the browser defaults.
- Always keep number + unit together: `128&nbsp;GB`, `3&nbsp;个`.

## 5. Fonts and loading

CJK fonts are megabytes, not kilobytes. See [fonts-and-loading.md](./fonts-and-loading.md) for subsetting, `unicode-range` shards, and the single-glyph shard trap.

## Checklist

- [ ] Latin/digits inside Han look the same size and weight as the Han around them.
- [ ] Han–Latin gap is present, consistent, ≤ ¼ em, produced by exactly one method.
- [ ] Centered headings do not end in a trailing full-width period, or the period is hung only after the heading is confirmed to stay on one line at three widths.
- [ ] Fixed copy reviewed at three widths; every `nowrap` still needed; no number+unit split.
- [ ] Dynamic text has no per-word `nowrap`.
