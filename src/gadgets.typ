// Talk gadgets adapted from GiggleLiu/sci-brain-slides v0.2.0 (MIT).
#import "colors.typ": colors

#let color-type = color

#let luminance(c) = {
  let channels = rgb(c).components().slice(0, 3).map(v => {
    let v = v / 100%
    if v <= 0.04045 { v / 12.92 } else { calc.pow((v + 0.055) / 1.055, 2.4) }
  })
  (0.2126, 0.7152, 0.0722).zip(channels).map(((w, v)) => w * v).sum()
}

#let on-color(c) = if luminance(c) > 0.179 { black } else { white }

// Mix into the deck canvas so tints follow light and dark palettes.
#let tint-paper(pal, c, k) = color.mix((c, k), (pal.canvas, 100% - k))

// Foreground tint: mix `k` of colour `c` into the palette's ink.
#let tint-ink(pal, c, k) = color.mix((c, k), (pal.text, 100% - k))

#let valid-size(value) = (
  type(value) == length and value.abs >= 0pt and value.em >= 0 and value != 0pt
)

#let make(pal) = {
  let tint = tint-paper.with(pal)
  let ink-tint = tint-ink.with(pal)
  let mono = "DejaVu Sans Mono"

  let rlink-fn = (url, body) => {
    assert(type(url) == str and url.len() > 0, message: "rlink url must be a nonempty string")
    link(url, underline(
      stroke: 0.6pt + tint(pal.muted, 62%),
      offset: 1.8pt,
      text(fill: ink-tint(pal.muted, 68%))[#body],
    ))
  }

  (
    // ── Prose comparison table ────────────────────────────────
    "compare_table": (
      ..rows,
      columns: auto,
      align: left + horizon,
      highlight: (),
      highlight-col: none,
      stripe: true,
      size: 1em,
    ) => {
      let all = rows.pos()
      assert(rows.named().len() == 0, message: "compare_table takes positional rows")
      assert(all.len() > 0 and type(all.first()) == array and all.first().len() > 0, message: "compare_table requires a nonempty header row")
      let head = all.first()
      let body = all.slice(1)
      let ncols = head.len()
      assert(all.all(row => type(row) == array and row.len() == ncols), message: "compare_table rows must have the same number of cells")
      assert(columns == auto or (type(columns) == array and columns.len() == ncols),
        message: "compare_table columns must match the number of table columns")
      assert(highlight-col == none or (type(highlight-col) == int and highlight-col >= 0 and highlight-col < ncols),
        message: "compare_table highlight-col must be a valid zero-based column index")
      assert(valid-size(size), message: "compare_table size must be a positive length")
      assert(type(highlight) == array and highlight.all(i => type(i) == int and i >= 0 and i < body.len()),
        message: "compare_table highlight must be an array of zero-based body row indices")
      let cols = if columns == auto { (1fr,) * ncols } else { columns }
      set par(leading: 0.48em)
      table(
        columns: cols,
        align: align,
        inset: (x: 8pt, y: 6.5pt),
        stroke: (x, y) => (
          bottom: if y == 0 { 1.1pt + pal.text } else { 0.5pt + pal.line },
          top: 0pt, left: 0pt, right: 0pt,
        ),
        fill: (x, y) => if y == 0 { pal.surface }
          else if highlight-col != none and x == highlight-col { tint(pal.accent, 11%) }
          else if (y - 1) in highlight { tint(pal.accent, 11%) }
          else if stripe and calc.odd(y - 1) { tint(pal.surface, 55%) }
          else { none },
        table.header(..head.map(h => text(size: size, weight: "bold", fill: pal.text)[#h])),
        ..body.enumerate().map(((i, r)) => {
          let row-emph = i in highlight
          r.enumerate().map(((j, cell)) => {
            let col-emph = highlight-col != none and j == highlight-col
            if row-emph {
              text(size: size, weight: "bold", fill: pal.accent)[#cell]
            } else if col-emph {
              text(size: size, weight: "bold", fill: ink-tint(pal.accent, 65%))[#cell]
            } else if j == 0 {
              text(size: size, weight: "bold", fill: pal.text)[#cell]
            } else {
              text(size: size, fill: pal.text)[#cell]
            }
          })
        }).flatten(),
      )
    },

    // ── Collaborator attribution ──────────────────────────────
    "avatar": (src, name, sub: none, size: 40pt) => {
      assert(type(src) == content, message: "avatar expects content; pass image(\"photo.png\") from your deck")
      assert(valid-size(size), message: "avatar size must be a positive length")
      align(center, stack(
        dir: ttb, spacing: 3.5pt,
        box(width: size, height: size, radius: 50%, clip: true,
          stroke: 1pt + tint(pal.accent, 55%),
          align(center + horizon, { set image(width: size, height: size, fit: "cover"); src })),
        text(size: 0.8em, weight: "bold", fill: pal.text)[#name],
        ..if sub != none { (text(size: 0.6em, fill: pal.muted)[#sub],) } else { () },
      ))
    },

    "avatar_chip": (src, name, sub: none, size: 30pt) => {
      let valid-src = type(src) == content or (
        type(src) == array and src.len() > 0 and src.all(el => type(el) == content)
      )
      assert(valid-src,
        message: "avatar_chip expects content or a nonempty array of content; pass image(\"photo.png\") from your deck")
      assert(valid-size(size), message: "avatar_chip size must be a positive length")
      let imgs = if type(src) == array { src } else { (src,) }
      box(
        inset: (x: 8pt, y: 4.5pt),
        radius: size,
        fill: pal.surface,
        stroke: 0.6pt + pal.line,
        grid(
          columns: (auto, auto), column-gutter: 7pt, align: horizon,
          stack(dir: ltr, spacing: -0.2 * size, ..imgs.map(im => box(
            width: size, height: size, radius: 50%, clip: true,
            stroke: 1.2pt + pal.canvas,
            align(center + horizon, { set image(width: size, height: size, fit: "cover"); im }),
          ))),
          align(left, stack(dir: ttb, spacing: 1.5pt,
            text(size: 0.8em, weight: "bold", fill: pal.text)[#name],
            ..if sub != none { (text(size: 0.6em, fill: pal.muted)[#sub],) } else { () },
          )),
        ),
      )
    },

    // ── Semantic inline links ─────────────────────────────────
    "term": (url, body) => {
      assert(type(url) == str and url.len() > 0, message: "term url must be a nonempty string")
      link(url, underline(
        stroke: (paint: tint(pal.accent, 65%), thickness: 0.8pt, dash: "densely-dotted"),
        offset: 1.8pt,
        evade: false,
        text(fill: ink-tint(pal.accent, 65%), weight: "bold")[#body],
      ))
    },

    "rlink": rlink-fn,

    // ── Slide-bottom synthesis & provenance ───────────────────
    "hl": (body) => text(fill: pal.accent, weight: "bold")[#body],

    "say": (body, size: 1em) => {
      assert(valid-size(size), message: "say size must be a positive length")
      block(width: 100%, above: 8pt, text(size: size, fill: pal.text)[#body])
    },

    "cite_note": (body) => block(width: 100%, above: 5pt, text(size: 0.8em, fill: pal.muted)[
      #text(size: 0.6em * 0.8, baseline: -0.8pt, fill: pal.accent)[$triangle.filled.r$] #h(3pt) #body
    ]),

    // ── Pure-Typst stacked bars & height fitting ──────────────
    "stacked_bar": (title, ..segments, height: 14pt) => {
      assert(valid-size(height), message: "stacked_bar height must be a positive length")
      assert(segments.named().len() == 0, message: "stacked_bar takes positional segments")
      let pos = segments.pos()
      let segs = if pos.len() == 1 and type(pos.first()) == array { pos.first() } else { pos }
      assert(segs.len() > 0, message: "stacked_bar requires at least one segment")
      let cycle = (pal.accent, pal.warning, pal.muted, pal.error)
      for s in segs {
        assert(type(s) == dictionary and "label" in s and "pct" in s,
          message: "stacked_bar segments must have label and pct fields")
        assert((type(s.pct) == int or type(s.pct) == float) and s.pct > 0,
          message: "stacked_bar segment pct must be a positive number")
        if "color" in s {
          assert(type(s.color) == color-type, message: "stacked_bar segment color must be a color")
        }
      }
      let resolved = segs.enumerate().map(((i, s)) => {
        let col = if "color" in s { s.color } else { cycle.at(calc.rem(i, cycle.len())) }
        (label: s.label, pct: s.pct, color: col)
      })
      block(width: 100%, below: 9pt)[
        #stack(dir: ttb, spacing: 3pt,
          text(size: 0.8em, weight: "bold", fill: pal.text)[#title],
          grid(
            columns: resolved.map(s => s.pct * 1fr), column-gutter: 1.5pt,
            ..resolved.map(s => rect(
              width: 100%, height: height, fill: s.color, radius: 2pt,
              align(center + horizon,
                text(size: 0.6em, weight: "bold", fill: on-color(s.color))[#if s.pct >= 12 [#s.pct%]]),
            )),
          ),
          text(size: 0.6em, fill: pal.muted)[
            #resolved.map(s => [
              #box(width: 6pt, height: 6pt, fill: s.color, radius: 1.5pt, baseline: -0.5pt)
              #h(2.5pt) #s.label (#s.pct%)
            ]).join([#h(7pt)])
          ],
        )
      ]
    },

    "fit_height": (target, body) => {
      assert(valid-size(target), message: "fit_height target must be a positive length")
      context {
        let height = measure(body).height
        if height > 0pt { scale(target.to-absolute() / height * 100%, reflow: true, body) } else { body }
      }
    },

    // ── QR / live-link frame ──────────────────────────────────
    "qr_card": (qr, title, url: none, url-label: auto, logo: none, horizontal: false, qr-frame: true) => {
      assert(type(qr) == content,
        message: "qr_card expects content; pass qrcode(\"...\") or image(\"qr.svg\") from your deck")
      assert(logo == none or type(logo) == content, message: "qr_card logo must be content or none")
      assert(url == none or (type(url) == str and url.len() > 0),
        message: "qr_card url must be a nonempty string or none")
      let framed-qr = if qr-frame {
        box(fill: white, inset: 4pt, radius: 3pt, stroke: 0.5pt + pal.line, qr)
      } else { qr }
      let link-line = if url != none {
        let disp = if url-label == auto {
          let stripped = if url.starts-with("https://") { url.slice(8) }
            else if url.starts-with("http://") { url.slice(7) }
            else { url }
          let clean = if stripped.ends-with("/") and stripped.len() > 1 { stripped.slice(0, -1) } else { stripped }
          text(font: mono, clean)
        } else { url-label }
        text(size: 0.6em)[#rlink-fn(url, disp)]
      } else { none }
      block(
        width: 100%, inset: (x: 12pt, y: 10pt), radius: 5pt,
        fill: pal.surface, stroke: 0.7pt + pal.line,
        if horizontal {
          let left-visual = if logo != none {
            grid(columns: (auto, auto), column-gutter: 8pt, align: horizon, logo, framed-qr)
          } else { framed-qr }
          grid(columns: (auto, 1fr), column-gutter: 10pt, align: horizon,
            left-visual,
            align(left, stack(dir: ttb, spacing: 3pt,
              text(size: 0.8em, weight: "bold", fill: pal.text)[#title],
              ..if link-line != none { (link-line,) } else { () },
            )))
        } else {
          align(center, stack(dir: ttb, spacing: 5pt,
            if logo != none {
              grid(columns: (1fr, 1fr), column-gutter: 8pt, align: center + horizon, logo, framed-qr)
            } else { framed-qr },
            text(size: 0.8em, weight: "bold", fill: pal.text)[#title],
            ..if link-line != none { (link-line,) } else { () },
          ))
        },
      )
    },
  )
}

// Bind the palette at the point of use, including overrides supplied to setup.
#let gadgets = (:)
#for name in make((:)).keys() {
  gadgets.insert(name, (..args) => context (make(colors()).at(name))(..args))
}
