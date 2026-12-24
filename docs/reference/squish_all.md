# Clamp out-of-range values to the limits, infinite values included

An `oob` function for continuous scales.
[`scales::squish()`](https://scales.r-lib.org/reference/oob.html) leaves
`-Inf` and `Inf` untouched by default, which sends them to the `NA`
colour; here they land on the low and high end of the palette.

## Usage

``` r
squish_all(x, range = c(0, 1))
```
