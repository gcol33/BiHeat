# Comparison statistics between two aligned matrices

A cell enters the correlations and error measures when both of its
values are finite. Cells with an `NA` or `NaN` on either side are
counted in `n_na`, the remaining cells with an infinite value in
`n_infinite`. The three ranges cover finite values only, so they can
serve as colour-scale limits.

## Usage

``` r
compare_pair(a, b)
```
