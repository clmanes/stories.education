---
version: 1
slug: "layouts"
primary_target: "layouts"
related_targets: ["assets/css/main.css"]
---

# Surface: blog (home, post, lists)

Scope: the whole Hugo blog (`layouts/`, `assets/css/main.css`). Mode: Read.
Audience: curious adults reading a STEAM idea, then running the Julia code in their own REPL.
Constraints: Italian primary, English translation; KaTeX on `math: true` pages; Chroma highlighting with classes.

## Direction contract

THESIS: Each post is a popular-science column in the tradition of Le Scienze's "Giochi matematici": a question, a line figure, a box to try. It refuses the default dev blog (sans, dark code slab, purple pills).

OWN-WORLD: White page, ink #1a1a1a, one red #c8102e for column marks and drop caps, warm grey #e9e4da only for the "Prova tu" code box. Hairline and double rules, no shadows, no rounded corners. Source Serif 4 for display and reading, Archivo for small labels, JuliaMono for code.

STORY: The reader sees the question in the title and standfirst, reads the idea, copies the code from the "Prova tu" box, runs it, and follows "Leggi anche" to the next column.

FIRST VIEWPORT: The masthead with the wordmark and a double rule. Below it the title at about 6rem, the italic standfirst and the byline (date, reading time, disciplines). Then a rule, the body column at 68ch with a red drop cap, and the line figure or a margin note in the right column on wide screens.

FORM: Grounded candidate 1 of 7 (Le Scienze / Mathematical Games column), chosen as the pick. seed:56ce49abb555159c

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

## Decisions
- No kicker above the title (craft floor ban): the disciplines go in the byline row.
- Memorable moment: the "Prova tu · Julia" box with its copy action, set as the column's puzzle box.
