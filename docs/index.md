# BiHeat

*two matrices in one heatmap*

BiHeat draws two numeric matrices of the same shape in one heatmap, such
as observed and predicted values, a mean and its variance, or
correlations and their p-values.

Each cell is split along a diagonal. The upper triangle shows the value
from one matrix and the lower triangle the value from the other, each on
its own colour gradient, and the plots are built with
[ggplot2](https://ggplot2.tidyverse.org). Both values for a row and
column sit in the same cell, so you can see where the two matrices agree
and where they differ, and decide which cells to look at more closely.

BiHeat supports:

- **Separate or shared colour scales.** Each triangle gets its own range
  when the matrices measure different things, or both share one range
  when their values are directly comparable.
- **Matrices with different row or column names.**
  [`breed()`](https://gillescolling.com/BiHeat/reference/breed.html)
  aligns the two on their shared names and reports the Pearson and
  Spearman correlation, the root mean square error (RMSE), the mean
  absolute error (MAE) and the number of missing cells.
- **Split cells inside a ggplot.**
  [`geom_biheat()`](https://gillescolling.com/BiHeat/reference/geom_biheat.html)
  draws the same cells as a layer, so facets, coordinate systems and
  other layers work as usual, and the `fill` scale stays free for them.
- **Legends for figure assembly.**
  [`bi_legend()`](https://gillescolling.com/BiHeat/reference/bi_legend.md)
  returns the paired colour key as a standalone grob, a grid graphical
  object, for figures where the panel is assembled separately.

Other packages draw related displays.
[corrplot](https://cran.r-project.org/package=corrplot) has
`corrplot.mixed()`, which draws one display above the diagonal of a
correlation matrix and another below it.
[ComplexHeatmap](https://bioconductor.org/packages/ComplexHeatmap/) can
split a cell through a custom `cell_fun`, alongside its clustering and
annotation tools. BiHeat splits every cell of two plain matrices and
gives each half its own gradient.

## Installation

``` r

# install.packages("pak")
pak::pak("gcol33/BiHeat")
```

## Usage

1.  Draw the heatmap from two matrices with
    [`biheat()`](https://gillescolling.com/BiHeat/reference/biheat.md).
2.  For more control, pair the matrices with
    [`breed()`](https://gillescolling.com/BiHeat/reference/breed.md),
    set rendering options with
    [`incubate()`](https://gillescolling.com/BiHeat/reference/incubate.md)
    and draw with
    [`plot()`](https://rdrr.io/r/graphics/plot.default.html).
3.  Pull the cell values back out as a data frame with
    [`comes_out()`](https://gillescolling.com/BiHeat/reference/comes_out.md).

``` r

library(BiHeat)

set.seed(1)
species   <- LETTERS[1:6]
sites     <- letters[1:8]
observed  <- matrix(runif(48), 6, 8, dimnames = list(species, sites))
noise     <- matrix(rnorm(48, sd = 0.1), 6, 8)
predicted <- observed + noise

biheat(observed, predicted)
```

![Heatmap of 6 species by 8 sites in which every cell is split along its
diagonal; the upper triangle shows the observed value on a white-to-red
gradient and the lower triangle the predicted value on a white-to-blue
gradient, and the two triangles of each cell have similar shades because
the predictions differ from the observations by small
noise](reference/figures/README-quick-1.png)

The first matrix fills the upper triangle (white to red) and the second
the lower triangle (white to blue). Where the two disagree, the halves
of a cell differ in shade.

The input is two numeric matrices. Where both carry row or column names,
they are matched on the names they share; an axis without names on both
sides is matched by position and needs the same length. [Getting started
with BiHeat](https://gillescolling.com/BiHeat/articles/BiHeat.html)
describes how the matrices are aligned and how missing cells are drawn.

## Pairing, styling and drawing in steps

[`biheat()`](https://gillescolling.com/BiHeat/reference/biheat.md) is a
shortcut for three steps.
[`breed()`](https://gillescolling.com/BiHeat/reference/breed.md) pairs
the two matrices into a clutch, an object holding both matrices aligned
on their shared names together with their comparison statistics:

``` r

clutch <- breed(observed, predicted)
clutch
#> <clutch>
#>   upper: observed (6 x 8)
#>   lower: predicted (6 x 8)
#>   align: intersect  (6 rows x 8 cols kept)
#>   cells: 48 finite / 48 total (0 NA)
#>   pearson: 0.955   rmse: 0.0908   mae: 0.0693
```

[`incubate()`](https://gillescolling.com/BiHeat/reference/incubate.md)
adds rendering options to a clutch, and each call adds to the options
set before. [`plot()`](https://rdrr.io/r/graphics/plot.default.html)
draws it:

``` r

clutch |>
  incubate(scale = "shared", split = "up") |>
  plot()
```

The verbs take a clutch and return one, so they chain.
[`switch_sides()`](https://gillescolling.com/BiHeat/reference/switch_sides.md)
swaps which matrix is on top,
[`straighten()`](https://gillescolling.com/BiHeat/reference/straighten.md)
flips the direction of the diagonal and
[`bothways()`](https://gillescolling.com/BiHeat/reference/bothways.md)
toggles between separate and shared colour scales:

``` r

clutch |>
  switch_sides() |>
  straighten() |>
  bothways() |>
  plot()
```

## Separate or shared colour scales

- `scale = "separate"` (the default) gives the upper and lower triangles
  their own ranges. Use it when the two matrices measure different
  things, such as a correlation and its p-value or a mean and its
  variance.
- `scale = "shared"` puts both triangles on one range, so the colours of
  the two halves can be compared directly. Use it when the matrices are
  in the same units, such as observed and predicted values or the
  accuracy of two models.

[Styling and
layout](https://gillescolling.com/BiHeat/articles/styling.html) covers
palettes, printed values, cell geometry, skewed values and the order of
rows and columns.

## Split cells inside a ggplot

[`geom_biheat()`](https://gillescolling.com/BiHeat/reference/geom_biheat.md)
draws the split cells as a ggplot2 layer from a data frame with one row
per cell, which is the shape
[`comes_out()`](https://gillescolling.com/BiHeat/reference/comes_out.md)
returns:

``` r

library(ggplot2)

cells <- comes_out(clutch)

ggplot(cells, aes(col, row, upper = upper, lower = lower)) +
  geom_biheat() +
  theme_biheat()
```

Each triangle carries its own gradient, so neither uses the `fill`
scale, which stays free for another layer. [Split cells inside a
ggplot](https://gillescolling.com/BiHeat/articles/geom-biheat.html)
shows faceting, continuous axes and layers drawn on top.

## Documentation

Start with [Getting started with
BiHeat](https://gillescolling.com/BiHeat/articles/BiHeat.html): from two
matrices to a split heatmap, how the matrices are aligned and what
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) returns.

- [Styling and
  layout](https://gillescolling.com/BiHeat/articles/styling.html):
  palettes, printed values, cell geometry and row and column order.
- [Split cells inside a
  ggplot](https://gillescolling.com/BiHeat/articles/geom-biheat.html):
  the
  [`geom_biheat()`](https://gillescolling.com/BiHeat/reference/geom_biheat.md)
  layer with facets, continuous axes and other layers.
- [Full reference](https://gillescolling.com/BiHeat/reference/): every
  function, grouped by job.

## Getting help

Questions and bug reports go to the [GitHub
issues](https://github.com/gcol33/BiHeat/issues). A bug report is
easiest to act on with a small reproducible example, for instance made
with [reprex](https://reprex.tidyverse.org/).

## Support

> “Software is like sex: it’s better when it’s free.” — Linus Torvalds

I’m a PhD student who builds R packages in my free time because I
believe good tools should be free and open. I started these projects for
my own work and figured others might find them useful too.

If this package saved you some time, buying me a coffee is a nice way to
say thanks. It helps with my coffee addiction.

[![Buy Me A
Coffee](https://img.shields.io/badge/-Buy%20me%20a%20coffee-FFDD00?logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/gcol33)

## License

BiHeat is licensed under MIT.

## Citation

``` text
Colling G (2026). _BiHeat: Diagonally Split Heatmaps for Paired Matrix
Visualization_. R package version 0.1.0,
<https://gillescolling.com/BiHeat/>.
```

BibTeX:

``` bibtex
@Manual{colling2026biheat,
  title = {BiHeat: Diagonally Split Heatmaps for Paired Matrix Visualization},
  author = {Gilles Colling},
  year = {2026},
  note = {R package version 0.1.0},
  url = {https://gillescolling.com/BiHeat/},
}
```

Download the citation as
[BibTeX](https://gillescolling.com/BiHeat/BiHeat.bib) or
[RIS](https://gillescolling.com/BiHeat/BiHeat.ris).
