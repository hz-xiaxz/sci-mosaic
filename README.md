# sci-mosaic

Scientific talks for [Typst](https://typst.app/), built on
[Mosaic](https://github.com/vincentarelbundock/mosaic). The package is two
things: a Mosaic theme with five palettes, and a set of research components
that go inside any cell. Three grids with named cells cover the shapes a
research talk keeps reaching for. Everything else is Mosaic and Typst.

sci-mosaic adapts the palettes, research components, and sample talk from
[sci-brain-slides](https://github.com/GiggleLiu/sci-brain-slides), originally
created by [GiggleLiu](https://github.com/GiggleLiu) and the sci-brain-slides
contributors. The original design came from the
[sci-brain](https://github.com/QuantumBFS/sci-brain) `write-slides` skill.
The Metropolis-inspired vibrant frame, callout and table enhancements, talk
gadgets, and dialogue builders are adapted from
[sci-brain-slides v0.2.0](https://github.com/GiggleLiu/sci-brain-slides/releases/tag/v0.2.0).

![Six slides from the starter talk: cover, two columns, a hero equation, a figure with commentary, two cards, and an inverted closing statement](docs/starter.png)

## Get started

Typst 0.15 or newer and [DejaVu Sans](https://dejavu-fonts.github.io/)
(`fonts-dejavu-core` on Debian and Ubuntu; already present in the Typst web
app). Math and monospace fonts ship with Typst.

```sh
typst init @preview/sci-mosaic:0.1.0 my-talk
cd my-talk
typst compile main.typ
```

Compile with `--input theme=dark` or `--input text-size=22` to try another
palette or a larger body size. Use `--input font="Your Installed Font"` to
change the body font. The starter and gallery also accept the `linux`,
`macos`, and `cjk_macos` presets from `sci.fonts`.

## Write a talk

```typst
#import "@preview/sci-mosaic:0.1.0" as sci
#import "@preview/mosaic:0.0.2" as m

#show: sci.setup.with(
  palette: "academic",
  title: [Measuring a noisy signal],
  authors: [Your name],
)
#set text(size: 22pt)

#m.slide(layout: "title")

#m.slide(columns: 2)[
  == What does averaging change?
][
  *One measurement* $ x_i = mu + epsilon_i $
][
  *Many measurements* $ "SE"(hat(mu)) = sigma / sqrt(N) $
]

#m.slide(sci.grids.spread)[
  == Standard error
][
  #sci.figbox([Standard error], image("error.svg"), caption: [Same scale.])
][
  Four times the samples halves the uncertainty.
]

#m.slide(sci.grids.focus, invert: true)[
  Check the noise before collecting more samples.
]
```

A `== Heading` on its own still opens an ordinary content slide, and a
`= Heading` a section slide, exactly as in Mosaic. An explicit `m.slide` does
not absorb a heading written before it, so a heading that belongs to a grid
slide goes in its first cell, as above. `#m.steps.pause` reveals the rest of a
slide on the next frame. `invert: true` flips any slide's polarity.

## What the package exports

**`setup`** applies the theme once. `palette` names one of the four palettes
or takes a palette dictionary; `footer` repeats text at the bottom left of
every numbered slide; `progress` toggles the progress line; `font`,
`font-mono`, and `font-math` name the families. Every other argument is an
ordinary Mosaic `setup` option: `title`, `subtitle`, `authors`, `date`,
`colors`, `handout`, `output`, `overflow`, and so on. Body size is a plain
`#set text(size: 22pt)` after setup; every other size in the theme is an em of
it.

**`palettes`** are plain eight-color dictionaries in Mosaic's vocabulary
(`canvas`, `surface`, `text`, `muted`, `line`, `accent`, `warning`, `error`).

| Palette | Appearance |
|---|---|
| `academic` | sci-brain's indigo on white |
| `dark` | Pale ink and a gold accent on slate |
| `minimal` | Black on white |
| `vibrant` | Teal on white |
| `brand(primary)` | A palette derived from one house color |

```typst
#show: sci.setup.with(palette: sci.palettes.brand(rgb("#aa1e2b")))
#show: sci.setup.with(palette: sci.palettes.dark + (accent: rgb("#7cc4ff")))
```

**`grids`** are Mosaic grid trees with named cells. Each opens with a
content-sized `header` cell; style a cell by its label.

| Grid | Cells | Use |
|---|---|---|
| `spread` | `header`, `figure` (2fr), `commentary` | Evidence beside interpretation |
| `hero` | `header`, `hero` | One centered equation or claim |
| `focus` | `focus` | One sentence alone; with `invert: true`, knocked out on the accent |

```typst
#show label("mosaic-cell-commentary"): set text(size: 0.8em)
```

Headings, the cover title, and a display equation in the `hero` cell carry
the accent, as sci-brain's ink did. An inverted `focus` slide takes the
accent as its ground with the type knocked out in the canvas color; without
`invert` it stays on the canvas.

The header is optional: Mosaic fills the leading cells that have no default,
so `#m.slide(sci.grids.spread)[figure][commentary]` leaves the heading band
empty. Two or three equal columns are `#m.slide(columns: 2)`.

Anything else is a grid composed in place. `sci.grids.rows` and
`sci.grids.columns` are Mosaic's constructors plus anonymous cells: `auto` is
a cell that needs no name, an integer is that many of them, and
`sci.grids.header` is the heading band to open with.

```typst
#m.slide(sci.grids.rows(
  sci.grids.header,
  sci.grids.columns(auto, auto),
  sci.grids.columns(3),
))[== Two on top, three below][left][right][a][b][c]
```

Anonymous cells are named by their path from the root, so the cells above are
`header`, `2-1`, `2-2`, `3-1`, `3-2`, `3-3`, and one is still addressable
when a rule or a `cells:` entry needs it: `show label("mosaic-cell-2-2")`.
Named cells, Mosaic nodes, and `m.grids.track` sizes mix in freely; ids made
only of digits and dashes are reserved for anonymous cells. The same
behavior is proposed for Mosaic's own constructors in
[vincentarelbundock/mosaic#9](https://github.com/vincentarelbundock/mosaic/pull/9);
once it ships, `sci.grids.rows` and `sci.grids.columns` become thin aliases.

`sci.grids.shape` is the terse spelling of rows of columns, the way
`m.slide(columns: 3)` is the terse spelling of one row. Each argument is a
row, and anonymous cells are named row-column:

| Shape | Meaning | Cells |
|---|---|---|
| `shape(3)` | the same as `columns: 3` | `header`, `1-1`, `1-2`, `1-3` |
| `shape(3, 2)` | a row of three over a row of two | `1-1` … `1-3`, `2-1`, `2-2` |
| `shape(3, (2, 1))` | second row: two columns, the first stacking two cells | …, `2-1-1`, `2-1-2`, `2-2` |
| `shape(("figure", "commentary"), 3)` | named cells in the first row | `figure`, `commentary`, `2-1` … |
| `shape(m.grids.track(2fr, 2), 3)` | the first row twice as tall | `1-1`, `1-2`, `2-1` … |

Inside a spec an integer is that many equal cells along the current axis, an
array is a split whose children take the other axis (so axes alternate with
depth), a string is a named cell, `auto` one anonymous cell, and
`m.grids.track(size, spec)` a sized one. `header: false` drops the heading
band and `gutter:` sets the gap between cells.

```typst
#m.slide(sci.grids.shape(3, 2))[== Three over two][a][b][c][d][e]
```

**Components** take content and label their parts (`<sci-callout>`, `<sci-figbox-caption>`,
`<sci-table-highlight>`, ...) and the theme's show rules paint them, so one
rule after `setup` restyles every instance.

| Component | Arguments |
|---|---|
| `callout` | `body, kind: "note", title: none, color: none, compact: false, size: auto` |
| `figbox` | `title, body, caption: none` |
| `data-table` | `..rows, highlight: (), highlight-col: none`. The first row is the header. |
| `stat` | `value, meaning, unit: none` |
| `punch` | `value, meaning, unit: none, source: none` |
| `spec-list` | `..records` with `term`, `desc`, optional `tag` |
| `theorem`, `definition`, `lemma`, `example`, `proof` | `body, title: none` |
| `conclusion-grid` | `..records` with `label`, `title`, `body`; `highlight: none, columns: 2` |
| `key-links` | `..(label, content)` pairs |
| `pacing` | `minutes` — a cumulative rehearsal clock, counted once per slide |

Callout kinds are `note`, `primary`, `secondary`, `warning`, `danger`, and
`plain`. Table row highlights count from the first body row at zero, and
`highlight-col` counts columns from the left at zero.

Cards, quotes, badges, dividers, figures, and progress indicators are Mosaic's
own `m.components`.

**`gadgets`** supplies palette-aware talk components. Destructure the names
you use from `sci.gadgets`. Lengths default to the surrounding text size where
appropriate.

| Gadget | Use |
|---|---|
| `compare_table(..rows, highlight: (), highlight-col: none, columns: auto)` | Compare prose across rows and columns |
| `avatar(image, name, sub: none)`, `avatar_chip(image, name, sub: none)` | Credit collaborators using one image or an array of images for a chip |
| `term(url, body)`, `rlink(url, body)`, `hl(body)` | Mark terms, reference links, and inline emphasis |
| `say(body)`, `cite_note(body)` | Add a takeaway or source line |
| `stacked_bar(title, ..segments)` | Plot records with `label`, numeric `pct`, and optional `color` |
| `fit_height(height, body)` | Scale content to a target height |
| `qr_card(qr, title, url: none)` | Frame QR artwork supplied by your deck and add a clickable URL |

**`chat-gadgets()`** returns opt-in transcript builders that use the deck colors.

```typst
#let (chat, msg, chat_sys) = sci.chat-gadgets()
#chat(
  chat_sys[Planning meeting],
  msg([A], name: [Researcher], me: true)[Which runs share a calibration?],
  msg([B], name: [Collaborator])[The runs from the same batch.],
  compact: true,
)
```

**`colors()`** reads the deck's resolved palette inside `context`, for the
figure drawn in Typst that should use the deck accent.

**`diagrams`** holds CeTZ helpers (`canvas`, `tensor`, `state`, `edge`,
`flowbox`) and pinit annotations (`pin`, `highlight`, `note`). `canvas` reads
the palette and states the CeTZ style once, so the helpers name no color:

```typst
#sci.diagrams.canvas(length: 1.5cm, {
  sci.diagrams.tensor((0, 0), "A", [$A$])
  sci.diagrams.tensor((3, 0), "B", [$B$])
  sci.diagrams.edge("A", "B")
})
```

The drawing packages (CeTZ 0.5.2, pinit 0.2.2) load only when these are
called.

**`theme`** is the passive Mosaic definition `setup` was built from, for a
variation that starts there: `m.themes.setup(sci.theme + (colors: ..))`.

The [gallery](gallery.typ) shows every palette, grid, and component; compile it
with `make previews`.

## What changed from sci-brain-slides

- No `deck = setup(..)` dictionary and no destructuring. Mosaic's deck record
  is the only state; `setup` is a show rule.
- No `sizes` token system. Body size is `set text`, everything else is em.
- No `twocol`, `threecol`, `band`, `cards`, `card`, `quote_pull`,
  `progress_dots`, `toc`, `title-slide`, or `focus-slide`: those are
  `m.slide(columns: ..)`, `m.grids`, `m.components`, the `toc` section
  variant, `m.slide(layout: "title")`, and an inverted `focus` grid.
- No `only` and `uncover`. Mosaic's `steps.pause` covers the reveal a research
  talk actually uses; `m.steps.on` and `m.steps.reveal` cover the rest.
- Mosaic 0.0.2 needs Typst 0.15 and its API is still moving, so this package
  makes no stability promise before Mosaic 1.0.

The `vibrant` palette uses teal title bars, vertically centered standard
slide bodies, and a progress footer. Pass `metropolis: false` to
`sci.setup` to use the regular frame. Set `font` in `sci.setup` to an
installed font family, a list of families, or a value such as `sci.fonts.linux`.

## Development

```sh
python3 tests/check.py   # or: make check
make previews            # previews/starter.pdf and previews/gallery.pdf
```

The checks install the working tree into a temporary package path, initialize
a fresh project from the template, compile the README example, the starter in
every palette at three body sizes, and the gallery in every palette with
Mosaic's overflow observation set to error, then exercise invalid inputs.
Python 3.11 or newer is needed only for the checks.

## License

[MIT](LICENSE). Copyright the sci-brain contributors, GiggleLiu and the
sci-brain-slides contributors, and Xuanzhe Xia. Mosaic, CeTZ, and pinit are
distributed under their own licenses.
