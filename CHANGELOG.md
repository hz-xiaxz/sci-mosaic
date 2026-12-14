# Changelog

## Unreleased

- Adapted the Metropolis-inspired vibrant frame, upgraded callouts, column
  highlighting, talk gadgets, dialogue builders, and platform font presets from
  [sci-brain-slides v0.2.0](https://github.com/GiggleLiu/sci-brain-slides/releases/tag/v0.2.0).
- Added a `font` CLI input to the starter and gallery.

## 0.1.0

First release: [sci-brain-slides](https://github.com/GiggleLiu/sci-brain-slides)
rebuilt on [Mosaic](https://github.com/vincentarelbundock/mosaic).

- Built on Mosaic 0.0.2. The progress line on an inverted slide is drawn in
  the knocked-out ink, so it stays visible on the accent ground of `focus`.
- Headings, the cover title, hero equations, and the ground of an inverted
  focus slide carry the palette accent, so the academic palette keeps
  sci-brain's indigo look.
- `grids.rows` and `grids.columns` accept `auto` for an anonymous cell and
  an integer for that many, naming them by their path from the root.
- `grids.shape(3, 2)` spells rows of columns the way `columns: 3` spells one
  row, with nesting, named cells, and track sizes inside the spec.
- One `setup`, five palettes (`academic`, `dark`, `minimal`, `vibrant`, and
  `brand(primary)`), three named-cell grids (`spread`, `hero`, `focus`).
- Fourteen research components that go inside any cell: callout, figbox,
  data-table, stat, punch, spec-list, theorem, definition, lemma, example,
  proof, conclusion-grid, key-links, pacing. Each is labeled `<sci-*>` and
  styled by show rules.
- `diagrams` submodule with CeTZ helpers (`canvas`, `tensor`, `state`, `edge`,
  `flowbox`) and pinit annotations (`pin`, `highlight`, `note`) that read the
  deck palette.
- Removed from the Touying version: the `setup` dictionary and its
  destructuring, the `sizes` token system (use `set text` and em units), the
  `twocol`, `threecol`, `band`, `cards`, `card`, `quote_pull`,
  `progress_dots`, `toc`, `title-slide`, and `focus-slide` functions, and the
  Touying `only` and `uncover` reveals. Mosaic covers each of them.
