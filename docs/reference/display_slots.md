# Display slot of each matrix row or column

Returns, for every row (or column) of the clutch in matrix order, the
slot it is drawn in. Without a manual order that is the matrix position
itself, so rows that share a label still get a slot each. A manual order
has to name every label exactly once.

## Usage

``` r
display_slots(levels, order, arg, what)
```
