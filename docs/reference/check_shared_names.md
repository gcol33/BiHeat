# Reject shared names that occur more than once on an axis

`shared` holds the names both matrices carry. Repeats of any other name
do not matter here, because all of its rows or columns are dropped.

## Usage

``` r
check_shared_names(shared, names_a, names_b, what)
```
