#' @keywords internal
`%||%` <- function(a, b) if (is.null(a)) b else a

#' @keywords internal
stop_biheat <- function(...) {
  stop(paste0(...), call. = FALSE)
}

#' Names that occur more than once, each listed once
#' @keywords internal
repeated_names <- function(x) {
  unique(x[duplicated(x)])
}

#' List names for an error message, shortened after the third
#' @keywords internal
list_names <- function(x) {
  shown <- utils::head(x, 3L)
  shown[!is.na(shown) & shown == ""] <- "\"\""
  if (length(x) > 3L) shown <- c(shown, "...")
  paste(shown, collapse = ", ")
}

#' Range of the finite values in a numeric vector
#'
#' `NA`, `NaN` and infinite values are left out, so the result can always
#' serve as colour-scale limits. Returns `empty` when no finite value remains.
#'
#' @keywords internal
finite_range <- function(x, empty = c(NA_real_, NA_real_)) {
  x <- x[is.finite(x)]
  if (length(x) == 0L) return(empty)
  range(x)
}

#' Clamp out-of-range values to the limits, infinite values included
#'
#' An `oob` function for continuous scales. [scales::squish()] leaves `-Inf`
#' and `Inf` untouched by default, which sends them to the `NA` colour; here
#' they land on the low and high end of the palette.
#'
#' @keywords internal
squish_all <- function(x, range = c(0, 1)) {
  scales::squish(x, range, only.finite = FALSE)
}
