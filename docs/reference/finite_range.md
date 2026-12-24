# Range of the finite values in a numeric vector

`NA`, `NaN` and infinite values are left out, so the result can always
serve as colour-scale limits. Returns `empty` when no finite value
remains.

## Usage

``` r
finite_range(x, empty = c(NA_real_, NA_real_))
```
