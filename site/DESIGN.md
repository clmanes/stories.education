---
name: stories.education
description: A popular-science column on STEAM ideas, each proved by a small Julia program the reader runs.
colors:
  ink: "#1a1a1a"
  ink-2: "#4a4743"
  paper: "#ffffff"
  red: "#c8102e"
  red-deep: "#9e0c24"
  box: "#e9e4da"
  rule: "#1a1a1a"
  hair: "#cfc9bd"
  syntax-blue: "#1d4a7a"
  syntax-green: "#2f5d2a"
  syntax-comment: "#5e5a52"
typography:
  display:
    fontFamily: "Source Serif 4, Iowan Old Style, Georgia, serif"
    fontSize: "clamp(2.75rem, 7vw, 6rem)"
    fontWeight: 700
    lineHeight: 0.98
    letterSpacing: "-0.025em"
  wordmark:
    fontFamily: "Source Serif 4, Iowan Old Style, Georgia, serif"
    fontSize: "clamp(1.75rem, 3.2vw, 2.5rem)"
    fontWeight: 800
    lineHeight: 1
    letterSpacing: "-0.01em"
  headline:
    fontFamily: "Source Serif 4, Iowan Old Style, Georgia, serif"
    fontSize: "clamp(1.8rem, 3.2vw, 2.6rem)"
    fontWeight: 700
    lineHeight: 1.1
    letterSpacing: "-0.015em"
  title:
    fontFamily: "Source Serif 4, Iowan Old Style, Georgia, serif"
    fontSize: "clamp(1.6rem, 2.4vw, 2rem)"
    fontWeight: 700
    lineHeight: 1.1
  subtitle:
    fontFamily: "Source Serif 4, Iowan Old Style, Georgia, serif"
    fontSize: "1.35rem"
    fontWeight: 700
    lineHeight: 1.1
  standfirst-lead:
    fontFamily: "Source Serif 4, Iowan Old Style, Georgia, serif"
    fontSize: "clamp(1.5rem, 2.8vw, 2.25rem)"
    fontWeight: 400
    lineHeight: 1.25
  standfirst:
    fontFamily: "Source Serif 4, Iowan Old Style, Georgia, serif"
    fontSize: "clamp(1.2rem, 1.8vw, 1.5rem)"
    fontWeight: 400
    lineHeight: 1.4
  body:
    fontFamily: "Source Serif 4, Iowan Old Style, Georgia, serif"
    fontSize: "1.25rem"
    fontWeight: 400
    lineHeight: 1.6
    fontFeature: "\"onum\", \"pnum\""
  caption:
    fontFamily: "Source Serif 4, Iowan Old Style, Georgia, serif"
    fontSize: "1rem"
    fontWeight: 400
    lineHeight: 1.4
  label:
    fontFamily: "Archivo, Helvetica Neue, Arial, sans-serif"
    fontSize: "0.8rem"
    fontWeight: 500
    letterSpacing: "0.12em"
  label-strong:
    fontFamily: "Archivo, Helvetica Neue, Arial, sans-serif"
    fontSize: "0.75rem"
    fontWeight: 700
    letterSpacing: "0.16em"
  meta:
    fontFamily: "Archivo, Helvetica Neue, Arial, sans-serif"
    fontSize: "0.85rem"
    fontWeight: 400
  code:
    fontFamily: "JuliaMono, ui-monospace, Menlo, Consolas, monospace"
    fontSize: "0.95rem"
    fontWeight: 400
    lineHeight: 1.55
rounded:
  none: "0"
spacing:
  s1: "0.5rem"
  s2: "1rem"
  s3: "1.5rem"
  s4: "2.5rem"
  s5: "4rem"
  measure: "45rem"
  page: "78rem"
  gutter: "clamp(1.25rem, 5vw, 6rem)"
components:
  code-box:
    backgroundColor: "{colors.box}"
    textColor: "{colors.ink}"
    typography: "{typography.code}"
    rounded: "{rounded.none}"
    padding: "1rem 1.1rem 1.1rem"
  code-box-caption:
    textColor: "{colors.red-deep}"
    typography: "{typography.label-strong}"
    padding: "0.55rem 1rem"
  code-output:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink-2}"
    typography: "{typography.code}"
    rounded: "{rounded.none}"
  button-copy:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    typography: "{typography.label-strong}"
    rounded: "{rounded.none}"
    padding: "0.3rem 0.7rem"
  button-copy-hover:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.paper}"
  button-copy-done:
    backgroundColor: "{colors.red}"
    textColor: "{colors.paper}"
  challenge:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    rounded: "{rounded.none}"
    padding: "{spacing.s3}"
  nav-link:
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    padding: "0.2rem 0"
  inline-code:
    backgroundColor: "{colors.box}"
    textColor: "{colors.ink}"
    typography: "{typography.code}"
    padding: "0.08em 0.3em"
---

# Design System: stories.education

## Overview

**Creative North Star: "The Puzzle Column"**

Every page is set like a popular-science magazine column in the tradition of the mathematical-games pages: a question in a large serif title, an italic standfirst, a reading column, a line figure in the margin, and a boxed program to try. The page is white paper, the text is ink, and one printer's red marks the column: drop cap, list markers, link underlines, the active section, focus. Structure comes from rules (hairlines, solid ink lines, double rules), never from cards, shadows or tints.

Density is that of print: a generous 20px reading serif on a 45rem measure, wide gutters, and a second column on wide screens that holds figures, not chrome. Small sans labels in tracked capitals name things (sections, boxes, the copy action) and stay small. Code is treated as part of the column, set in a warm grey box with a ruled caption bar, not as a dark terminal slab.

**Key Characteristics:**
- White paper, near-black ink, one red; warm grey only behind code.
- Three-family pairing: Source Serif 4 for reading and display, Archivo for labels, JuliaMono for code and math symbols.
- Square corners everywhere; rules and double rules carry all structure.
- Flat: no shadows anywhere.
- Two-column reading grid on wide screens (text plus margin figure), single column below 40rem.

## Colors

A print palette: ink on white, one red for the column's marks, a warm grey reserved for code.

### Primary
- **Column Red** (`red`): drop cap, list markers, link underline color, link hover, active nav underline, `#` before tags, focus outline, text selection, the copy button's done state, byline discipline links.
- **Deep Column Red** (`red-deep`): small tracked labels on boxes ("Prova tu · Julia", the challenge label, "Leggi anche") and keywords in highlighted code. Used where red text sits small or on the grey box.

### Neutral
- **Ink** (`ink`): body text, headings, wordmark; also the `rule` color for structural lines.
- **Ink Grey** (`ink-2`): standfirst, byline, captions, blockquotes, colophon, output code, secondary nav (language switch).
- **Paper** (`paper`): page background and the output box.
- **Proof Grey** (`box`): only the "Prova tu" code box and inline code.
- **Hairline** (`hair`): soft dividers: tags separator, `hr`, table rows.

### Syntax
- **Press Blue** (`syntax-blue`): types, builtins, numbers.
- **Press Green** (`syntax-green`): strings.
- **Comment Grey** (`syntax-comment`): comments, set italic.

### Named Rules
**The One Red Rule.** Red is the only chromatic accent in the page chrome. It marks; it never fills an area larger than a button, and never tints a background.

**The Grey Box Rule.** Proof Grey belongs to code alone (the try box and inline code). No other surface is tinted.

## Typography

**Display Font:** Source Serif 4 (with Iowan Old Style, Georgia, serif)
**Body Font:** Source Serif 4, optical sizing on
**Label Font:** Archivo (with Helvetica Neue, Arial, sans-serif)
**Mono Font:** JuliaMono (with ui-monospace, Menlo, Consolas)

**Character:** A bookish serif carries both the heavy display and the reading text; a narrow-tracked grotesque speaks only in small captions; JuliaMono gives code its full Unicode math (≤, π, ∈).

### Hierarchy
- **Display** (700, clamp 2.75 to 6rem, 0.98, -0.025em): post and list titles only.
- **Wordmark** (800, clamp 1.75 to 2.5rem): masthead; 1.05rem in the colophon.
- **Headline** (700, clamp 1.8 to 2.6rem, -0.015em): post titles in lists; 1.6rem in "Leggi anche".
- **Title** (700, clamp 1.6 to 2rem): section heads in the prose. **Subtitle** (700, 1.35rem): h3.
- **Standfirst** (italic 400, clamp 1.2 to 1.5rem, 1.4, ink-2, max 56ch): the question under a title. The lead variant on the home page is larger (clamp 1.5 to 2.25rem, max 40ch) and in ink.
- **Body** (400, 1.25rem / 1.6, 1.125rem below 40rem): 45rem measure (about 68ch), oldstyle proportional figures, auto hyphenation, pretty wrapping.
- **Caption** (italic 400, 1rem, 1.4, ink-2): figure captions.
- **Label** (Archivo 500, 0.8rem, 0.12em, uppercase): nav links, table headers (0.08em).
- **Label strong** (Archivo 700, 0.75rem, 0.16em, uppercase, red-deep): box captions and section labels.
- **Meta** (Archivo 400, 0.85rem, ink-2): byline, tags, pager, colophon; items in the byline separated by a middle dot.
- **Code** (JuliaMono 400, 0.95rem / 1.55; 0.8rem on phones, wrapped with hanging indent).

### Named Rules
**The Labels Name Things Rule.** Tracked Archivo capitals label a box, a nav item, a table column or a section; they never sit above a title as a kicker. Disciplines go in the byline.

**The Serif Speaks Rule.** Anything read as a sentence (titles, standfirst, body, captions) is in Source Serif 4. Archivo never sets running text.

## Layout

One centered page column (max 78rem) with a fluid gutter (clamp 1.25rem to 6rem). The masthead (wordmark left, nav right, aligned to baseline) closes with a double rule. Post heads stack title, standfirst and byline, then a solid 1px ink rule opens the prose.

The prose is a two-column grid: the reading column at the 45rem measure and a flexible margin column separated by a 4rem gap. From 72rem, figures move into the margin column, set off by a left rule (max 26rem). Below 40rem everything collapses to one column, the masthead stacks, and code boxes bleed to the screen edge (no side borders).

Vertical rhythm uses the five-step scale (s1 to s5: 0.5, 1, 1.5, 2.5, 4rem). Paragraphs and blocks are spaced by s3; section heads open with s4; major sections (related posts, footer) with s5 and a double rule.

## Elevation & Depth

Completely flat. No shadows exist in the system. Depth and grouping come from line weight: a hairline (1px `hair`) for soft separation, a solid 1px ink rule for structure, a dashed rule for program output, and a 4px double rule for the strongest breaks (masthead, related posts, colophon, challenge box).

### Named Rules
**The Rules Not Shadows Rule.** Separate with a rule, never with elevation or a tinted card. Pick the line weight by importance: hairline, solid, double.

## Shapes

Square corners throughout (radius 0): boxes, buttons, inline code, focus outline. Borders are the form language: solid 1px for the try box, dashed 1px for the output box, 4px double for the challenge. The focus ring is a 2px red outline offset 3px.

## Components

### Code box ("Prova tu")
The signature component. A figure with a 1px ink border on Proof Grey. Its caption bar is a ruled strip in label-strong red-deep ("Prova tu · Julia", or the language name in capitals), with the copy button at the right. Code sits below with no background of its own, highlighted in the press palette (red-deep keywords, blue types and numbers, green strings, italic grey comments).

### Output box ("Risultato")
Same frame on paper with dashed border and dashed caption rule; caption and code in ink-2. No copy button.

### Copy button
- **Shape:** square, 1px ink border, padding 0.3rem 0.7rem.
- **Default:** paper background, ink text in the caption's tracked capitals.
- **Hover:** ink fill, white text (0.2s, ease-out-expo curve).
- **Done:** red fill and border, white text, label switches to "Copiato" for 2s.
- Hidden until JavaScript confirms the clipboard API.

### Challenge ("Ora tocca a te")
An aside closing the column: 4px double ink border, s3 padding, a red-deep label-strong label, body text inside.

### Navigation
Archivo labels in tracked capitals. Active page carries a 2px red underline; hover turns text red. The language switch is in ink-2. On phones the nav sits on one row under the wordmark (1rem gap, tracking tightened to 0.07em). Below 40rem, wrapped code lines hang at 8ch, deeper than any statement indent.

### Post list entry
Each entry opens with a 1px ink rule, a headline-size title link (no underline, red on hover), and the italic standfirst at 1.2rem.

### Margin figure
Line drawings in ink and red on white, with an italic caption. In the margin column from 72rem, inline below.

### Drop cap
The first letter of each post: 4.6em, 700, red, floated over about three lines.

## Do's and Don'ts

### Do:
- **Do** keep red to marks: drop cap, markers, underlines, active state, focus, the done state.
- **Do** separate with rules: hairline (`hair`), solid 1px ink, or 4px double for the strongest breaks.
- **Do** set every reading text in Source Serif 4 at the 45rem measure with oldstyle figures.
- **Do** put every runnable program in the "Prova tu" box with a copy button, and its result in the dashed output box.
- **Do** keep corners square and surfaces flat.

### Don't:
- **Don't** add shadows, rounded corners or tinted cards.
- **Don't** use Proof Grey for anything but code.
- **Don't** set a dark code slab; code lives on the grey box in ink.
- **Don't** place a tracked label above a title as a kicker; disciplines belong in the byline.
- **Don't** set running text in Archivo or add a second accent hue outside syntax highlighting.

## Logo

`static/logo.svg` is the full logo: the mark (a square in ink with a red quarter arc, one red point inside and one ink point outside, the Monte Carlo figure reduced to a sign; the arc is centred on the bottom-right corner, so the red point sits towards that corner and the ink point in the top-left one, each clear of the stroke) followed by the wordmark "stories.education" in Source Serif 4 800, converted to outlines and kerned. The mark alone is `static/favicon.svg`, and `layouts/_partials/logo-mark.html` inlines it in the masthead at 0.78em before the text wordmark (`currentColor` for the ink parts). The wordmark in the masthead stays live text.

### Column name

Under the wordmark the masthead carries the column name, *Un passo alla volta* / *One Step at a Time* (i18n key `column`): Source Serif 4 italic in `--ink-2`, aligned with the start of the wordmark text (`padding-left: calc(1.08 * var(--wm))`, the mark width plus its gap). The home `<title>` is "column · stories.education"; `stories.education` stays the brand in `og:site_name` and JSON-LD `name`, with the column as `alternateName`. The social cards `static/images/social-it.png` and `social-en.png` repeat wordmark, column name and description; their quarter circle is centred on the bottom-right corner, like the arc of the mark, so the red points fall inside it and the ink points outside.
