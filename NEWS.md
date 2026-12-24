# BiHeat 0.1.0

First release.

* `biheat()` draws two matrices of the same shape in one heatmap, splitting
  every cell along a diagonal.
* `breed()`, `incubate()` and `plot()` expose the same drawing as a
  three-stage lifecycle around a `clutch` object, which carries the aligned
  matrices, a tidy long form, and comparison statistics.
* `breed()` aligns the two matrices on shared row and column names and
  records what was dropped. Names that are `NA` or empty align like any other
  name. Repeated names are kept when both name vectors are identical;
  otherwise a repeated name that both matrices share raises an error, and one
  that only a single matrix carries is dropped and reported.
* `row_order` and `col_order` take a permutation of the labels and name the
  repeated ones when an axis has labels that are not unique.
* The comparison statistics of a clutch use the cells whose two values are
  both finite. `meta$n_na` and `meta$n_infinite` count the remaining cells,
  and the value ranges in `meta` cover finite values only. `NA` values are
  drawn in `na_colour`; `-Inf` and `Inf` take the two ends of the palette.
* The panel of `biheat()` ends at the edge of the outermost cells, so the
  axis labels sit next to the rows and columns they name.
* `switch_sides()`, `straighten()`, `bothways()` and `comes_out()` operate
  clutch-in, clutch-out.
* `geom_biheat()` draws split cells as a ggplot2 layer. Each triangle carries
  its own gradient, leaving the `fill` scale free for other layers.
* `bi_legend()` returns the paired-palette key as a standalone grob.
* `palettes()` bundles a pair of gradient palettes; `theme_biheat()` supplies
  a minimal heatmap theme.
* Three vignettes: `vignette("biheat")` for the clutch, alignment, and the
  lifecycle, `vignette("styling")` for the rendering options, and
  `vignette("geom-biheat")` for the ggplot2 layer.
