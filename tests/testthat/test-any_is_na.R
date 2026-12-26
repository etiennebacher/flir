lint_message <- "anyNA(x) is better than any(is.na(x))."

test_that("any_is_na_linter skips allowed usages", {
  linter <- any_is_na_linter()

  expect_no_lint("x <- any(y)", linter)
  expect_no_lint("y <- is.na(z)", linter)

  # negation shouldn't list
  expect_no_lint("any(!is.na(x))", linter)
  expect_no_lint("any(!is.na(foo(x)))", linter)

  # extended usage of ... arguments to any is not covered
  expect_no_lint("any(is.na(y), b)", linter)
  expect_no_lint("any(b, is.na(y))", linter)
  expect_no_lint("all(!is.na(y), b)", linter)
  expect_no_lint("all(b, !is.na(y))", linter)
  expect_no_lint("all(!!is.na(x))", linter)
})

test_that("any_is_na_linter blocks disallowed usages", {
  linter <- any_is_na_linter()

  expect_lint("any(is.na(x))", lint_message, linter)
  expect_lint("any(is.na(foo(x)))", lint_message, linter)

  # na.rm doesn't really matter for this since is.na can't return NA
  expect_lint("any(is.na(x), na.rm = TRUE)", lint_message, linter)

  # also catch nested usage
  expect_lint("foo(any(is.na(x)))", lint_message, linter)
})

test_that("NA %in% x is also found", {
  linter <- any_is_na_linter()
  lint_message <- "anyNA(x) is better than NA %in% x."

  expect_lint("NA %in% x", lint_message, linter)
  expect_lint("NA_real_ %in% x", lint_message, linter)
  expect_no_lint("NA_not_a_sentinel_ %in% x", linter)
})

test_that("all(!is.na(x)) is also found and fixed", {
  linter <- any_is_na_linter()
  lint_message <- "!anyNA(x) is better than all(!is.na(x))."

  expect_lint("all(!is.na(x))", lint_message, linter)
  expect_lint("all(!is.na(foo(x)))", lint_message, linter)
  expect_lint("all(!is.na(x), na.rm = TRUE)", lint_message, linter)
  expect_lint("all(na.rm = TRUE, !is.na(x))", lint_message, linter)
  expect_lint("foo(all(!is.na(x)))", lint_message, linter)

  # Only one lint reported when all default linters are active
  expect_equal(nrow(lint_text("all(!is.na(x))")), 1L)

  expect_fix("all(!is.na(x))", "!anyNA(x)")
  expect_fix("all(!is.na(x))", "!anyNA(x)", linters = linter)
  expect_fix("all(!is.na(foo(x)))", "!anyNA(foo(x))")
  expect_fix("all(!is.na(x), na.rm = TRUE)", "!anyNA(x)")
  expect_fix("all(na.rm = TRUE, !is.na(x))", "!anyNA(x)")
  expect_fix("foo(all(!is.na(x)))", "foo(!anyNA(x))")
})
