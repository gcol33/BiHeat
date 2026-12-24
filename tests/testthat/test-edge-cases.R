draw_quietly <- function(p) {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  print(p)
  invisible(p)
}

panel_fills <- function(p) {
  g <- ggplot2::ggplotGrob(p)
  panels <- g$grobs[grepl("^panel", g$layout$name)]
  lapply(panels, function(panel) {
    polys <- Filter(function(ch) inherits(ch, "polygon"), panel$children)
    polys[[1L]]$gp$fill
  })
}

test_that("rows sharing a label each keep their own slot", {
  a <- matrix(1:6, 3, 2, dimnames = list(c("A", "A", "B"), NULL))
  p <- plot(breed(a, a + 1), legend_position = "none")
  built <- ggplot2::ggplot_build(p)
  upper <- built$data[[1L]]

  expect_equal(length(unique(upper$group)), 6L)
  expect_equal(range(upper$y), c(-3.46, -0.54))
  expect_equal(built$layout$panel_params[[1L]]$y$get_labels(),
               c("A", "A", "B"))
})

test_that("duplicated names are never dropped silently by alignment", {
  a <- matrix(1:6, 3, 2, dimnames = list(c("A", "A", "B"), c("x", "y")))
  cl <- breed(a, a + 1)
  expect_equal(dim(cl$upper), c(3L, 2L))
  expect_equal(cl$align_report$rows_kept, 3L)

  b <- a[c(3, 1, 2), ]
  expect_error(breed(a, b), "Duplicated row names \\(A\\)")
  expect_equal(dim(breed(a, b, align = "by_position")$upper), c(3L, 2L))

  cols <- matrix(1:4, 2, 2, dimnames = list(NULL, c("x", "x")))
  other <- matrix(1:4, 2, 2, dimnames = list(NULL, c("x", "y")))
  expect_error(breed(cols, other), "Duplicated column names")
})

test_that("a manual order has to name every label exactly once", {
  a <- matrix(1:6, 3, 2, dimnames = list(c("A", "B", "C"), c("x", "y")))
  cl <- breed(a, a)
  expect_error(plot(cl, row_order = c("A", "B", "B", "C")), "permutation")
  expect_error(plot(cl, col_order = c("x", "y", "y")), "permutation")

  p <- plot(cl, row_order = c("C", "A", "B"), legend_position = "none")
  upper <- ggplot2::ggplot_build(p)$data[[1L]]
  centre_y <- round(colMeans(matrix(upper$y, nrow = 3L)))
  expect_equal(centre_y[1:3], c(-2, -3, -1))
})

test_that("a triangle without finite values renders without warnings", {
  na <- matrix(NA_real_, 2, 2)
  expect_no_warning(draw_quietly(plot(breed(na, matrix(1:4, 2, 2)))))
  expect_no_warning(draw_quietly(plot(breed(na, na), scale = "shared")))
  expect_no_warning(
    draw_quietly(plot(breed(matrix(numeric(0), 0, 3), matrix(numeric(0), 0, 3))))
  )
})

test_that("infinite values are clamped to the ends of the palette", {
  u <- matrix(c(1, 2, -Inf, Inf), 2, 2)
  p <- plot(breed(u, matrix(1:4, 2, 2)), legend_position = "none")
  expect_no_error(draw_quietly(p))
  expect_equal(attr(p, "clutch_spec")$upper_range, c(1, 2))

  upper <- ggplot2::ggplot_build(p)$data[[1L]]
  fill <- upper$fill[!duplicated(upper$group)]
  expect_equal(toupper(fill), c("#FFFFFF", "#FF0000", "#FFFFFF", "#FF0000"))

  expect_equal(finite_range(c(NA, -Inf, 3, 1, Inf)), c(1, 3))
  expect_equal(safe_range(c(NA, Inf)), c(0, 1))
  expect_equal(map_colour(c(-Inf, Inf), c(0, 1), function(t) t, NA), c(0, 1))
})

test_that("breed() stays silent on a constant matrix", {
  expect_no_warning(cl <- breed(matrix(1, 2, 2), matrix(1:4, 2, 2)))
  expect_true(is.na(cl$meta$pearson))
})

test_that("name overrides reach the tidy data", {
  u <- matrix(1:6, 2, 3)
  l <- matrix(7:12, 2, 3)
  cl <- incubate(breed(u, l), upper_name = "obs", lower_name = "pred")
  expect_equal(attr(comes_out(cl), "upper_name"), "obs")
  expect_equal(attr(comes_out(cl), "lower_name"), "pred")
  expect_output(print(comes_out(cl)), "upper = obs")
})

test_that("geom_biheat() uses one colour range across facet panels", {
  cells <- data.frame(
    x = c(1, 2, 1, 2), y = 1, f = c("a", "a", "b", "b"),
    up = c(0, 1, 0, 100), lo = c(0, 1, 0, 1)
  )
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, upper = up, lower = lo)) +
    geom_biheat() +
    ggplot2::facet_wrap(~f)
  fills <- panel_fills(p)

  expect_equal(toupper(fills[[2L]][2L]), "#FF0000")
  expect_false(identical(toupper(fills[[1L]][2L]), "#FF0000"))
  expect_equal(fills[[1L]][3:4], fills[[2L]][3:4])
})

test_that("names that are NA or empty align like any other name", {
  a <- matrix(1:6, 3, 2, dimnames = list(c("a", NA, "c"), c("x", "")))
  b <- a[c(2, 3, 1), c(2, 1)] * 10
  cl <- breed(a, b)

  expect_equal(rownames(cl$upper), c("a", NA, "c"))
  expect_equal(colnames(cl$lower), c("x", ""))
  expect_equal(unname(cl$lower), unname(a) * 10)
  expect_equal(cl$align_report$rows_kept, 3L)

  extra <- rbind(b, d = c(0, 0))
  cl <- breed(a, extra)
  expect_equal(unname(cl$lower), unname(a) * 10)
  expect_equal(cl$align_report$rows_dropped_b, "d")
  expect_no_error(draw_quietly(plot(cl)))
})

test_that("comparison statistics use the cells that are finite on both sides", {
  u <- matrix(c(1, 2, -Inf, Inf, 3, NA, 5, 6), 2, 4)
  l <- matrix(c(2, 3, 0, 0, 4, 9, 6, Inf), 2, 4)
  meta <- breed(u, l)$meta

  expect_equal(meta$n_cells, 8L)
  expect_equal(meta$n_finite, 4L)
  expect_equal(meta$n_na, 1L)
  expect_equal(meta$n_infinite, 3L)
  expect_equal(meta$upper_range, c(1, 6))
  expect_equal(meta$lower_range, c(0, 9))
  expect_equal(meta$shared_range, c(0, 9))
  expect_equal(meta$pearson, 1)
  expect_equal(meta$rmse, 1)
  expect_equal(meta$mae, 1)

  expect_output(print(breed(u, l)), "4 finite / 8 total \\(1 NA, 3 infinite\\)")
  expect_output(print(breed(l[, 1:3], l[, 1:3])), "\\(0 NA\\)")

  swapped <- switch_sides(breed(u, l))
  expect_equal(attr(plot(swapped), "clutch_spec")$upper_range, c(0, 9))
  expect_equal(attr(plot(swapped, scale = "shared"), "clutch_spec")$lower_range,
               c(0, 9))
})

test_that("the panel ends on the edge of the outermost cell slots", {
  m <- matrix(1:12, 3, 4)
  for (inset in c(0, 0.04, 0.2)) {
    p <- plot(breed(m, m), legend_position = "none", cell_inset = inset)
    params <- ggplot2::ggplot_build(p)$layout$panel_params[[1L]]
    expect_equal(params$x.range, c(0.5, 4.5))
    expect_equal(params$y.range, c(-3.5, -0.5))
  }
})

test_that("repeated names only one matrix carries are dropped and reported", {
  a <- matrix(1:8, 4, 2,
              dimnames = list(c("A", "B", "unk", "unk"), c("x", "y")))
  b <- a[c("B", "A"), ] * 10

  cl <- breed(a, b)
  expect_equal(cl$upper, a[c("A", "B"), ])
  expect_equal(cl$lower, a[c("A", "B"), ] * 10)
  expect_equal(cl$align_report$rows_dropped_a, c("unk", "unk"))
  expect_output(print(cl), "dropped: 2 rows, 0 cols")

  flipped <- breed(t(b), t(a))
  expect_equal(flipped$align_report$cols_dropped_b, c("unk", "unk"))

  # A repeat on one side is ambiguous as soon as the other side has the name.
  expect_error(breed(a, rbind(b, unk = 0)), "Duplicated row names \\(unk\\)")
})

test_that("a manual order on repeated labels names those labels", {
  a <- matrix(1:6, 3, 2, dimnames = list(c("A", "A", "B"), c("x", "x")))
  cl <- breed(a, a)
  expect_error(plot(cl, row_order = c("B", "A", "A")),
               "`row_order` needs unique row labels.*\\(A\\)")
  expect_error(plot(cl, col_order = c("x", "x")),
               "`col_order` needs unique column labels.*\\(x\\)")
  expect_equal(list_names(c("a", NA, "", "d")), "a, NA, \"\", ...")
})
