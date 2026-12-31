<!-- Parent skill: skills/bs-typography/SKILL.md -->
<!-- Open this file when: choosing font files, self-hosting web fonts, fixing font-swap flashes or layout shift, or shipping CJK web fonts -->

# Fonts and Loading

> **Parent skill**: [../SKILL.md](../SKILL.md)
> **Covers**: Step 3 font choice details and Step 5 checks S5 and R4 (font swap).

## 1. Why text flashes and jumps

The browser first paints with a local fallback font and swaps to the web font when it arrives. This is a flash of unstyled text (FOUT). The fallback almost never has the web font's widths and vertical metrics. A few pixels per line are enough to re-wrap a heading, which moves everything below it (layout shift).

## 2. Calibrate the fallback

Declare a dedicated `@font-face` for the fallback and tune it to the web font:

```css
@font-face {
  font-family: "Newsreader Fallback";
  src: local("Georgia");
  size-adjust: 104%;        /* match average glyph width */
  ascent-override: 92%;     /* match line box top */
  descent-override: 24%;    /* match line box bottom */
  line-gap-override: 0%;    /* match default line gap */
}
body { font-family: "Newsreader", "Newsreader Fallback", serif; }
```

The percentages above are placeholders. Compute the real values from both fonts' metrics using tools such as [Capsize](https://seek-oss.github.io/capsize/), [Fontaine](https://github.com/unjs/fontaine), or framework helpers like `next/font`, then confirm visually.

- `size-adjust` matters most because it fixes the width and therefore the re-wrapping.
- `ascent-override`, `descent-override`, and `line-gap-override` fix vertical line-box metrics. Per MDN browser-compat-data, Chrome 87 and Firefox 89 support them, and Safari added all three in 27.3. `size-adjust` itself starts at Safari 17. On Safari older than 27.3, only `size-adjust` can be used to reduce reflow. Re-check before relying on this.
- Individual glyph widths still differ. The goal is "no re-wrap of key headings, minimal shift", not pixel identity.

Verify: throttle the network, load the page, and compare the heading line count and the content position before and after the swap.

## 3. Latin vs CJK payloads

| | Typical size | Main problem | Strategy |
|--|--|--|--|
| Latin | tens of KB | Layout shift on swap | Fallback metric overrides (§2) |
| CJK | several MB to tens of MB | Download time | Subset or shard (below) |

- **Fixed copy** (landing pages, docs pages that rarely change): subset the font to the glyphs actually used.
- **Changing content**: split the font into `unicode-range` shards so the browser downloads only the ranges a page uses.
- **Single-glyph shard trap:** using even one glyph from a shard downloads the whole shard. Example: on the English page of a bilingual site, a 「中」 language toggle rendered in the Chinese web font pulls a CJK shard for one character. Give that element a system font, or render it as SVG.

## 4. Rendering

`-webkit-font-smoothing` (macOS) changes apparent weight. `auto` keeps more gray edge pixels, while `antialiased` renders thinner, so counters look more open and text looks lighter. Decide it once and spec it. Do not toggle it to fix one heavy paragraph; tune tracking, leading, or weight instead (SKILL.md rule 8).

## 5. Font shortlist (starting points, not requirements)

- **Sans:** Inter (open source), Geist (open source); Söhne (commercial), PP Neue Montreal (commercial), Suisse Int'l (commercial)
- **Serif:** Newsreader (open source), Lora (open source), Halant (open source); Tiempos Text (commercial), PP Editorial New (commercial), Signifier (commercial)
- **Mono:** Paper Mono (open source); Berkeley Mono (commercial), Söhne Mono (commercial), MonoLisa (commercial), Operator Mono (commercial)

Verify the exact license terms before shipping any font.

## 6. Paragraph-level tools

Browsers break lines greedily, one line at a time. For **fixed-width, static copy** where the rag or justified word gaps matter, whole-paragraph tools can precompute better breaks: [Good Rag](https://goodrag.design/) (left-aligned rag, tracking, word spacing) and [Justif](https://github.com/lyallcooper/justif) (justified text). Do not bake precomputed manual breaks into responsive fluid containers; they break once the container width changes.

## Checklist

- [ ] Every web font declares a calibrated fallback `@font-face` (`size-adjust` + vertical metric overrides), or the spec records why that is unnecessary (S5).
- [ ] CJK web fonts are subsetted (fixed copy) or `unicode-range`-sharded (dynamic copy), with no single-glyph shard trigger (such as a 「中」 language switch on an English page).
- [ ] Throttled-network test confirms key headings keep the same line count and layout shift is minimal across font swap.
