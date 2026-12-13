library(jsonlite)

# also loads data.table, and gives `meas`, print_largest_n() and
# print_time_at_n() (both return their table invisibly)
source("src/_report/tables.r")
source("src/_common/data.r")

out_dir <- "presentation/src/data"
write_out <- function(x, name) {
  write_json(
    x, file.path(out_dir, name),
    auto_unbox = TRUE, digits = NA, dataframe = "rows"
  )
}

# Fixtures: the fit of each real function on every dataset, to check the
# TypeScript ports of the presentation against
fixture_functions <- list(
  monotone = function(x) monotone::monotone(x),
  pooled_pava = function(x) monotone::legacy(x, number = 9),
  isoreg = function(x) stats::isoreg(x)$yf,
  iso_pava = function(x) Iso::pava(x),
  isoreg_dp = function(x) directlabels::isoreg_dp(x),
  iso_mean = function(x) logcondens::isoMean(x, rep(1, length(x)))
)
set.seed(1)
fixtures <- list()
for (n in c(2, 11, 24, 100)) {
  for (data_name in names(data_list)) {
    x <- as.numeric(data_list[[data_name]](n))
    fixtures[[length(fixtures) + 1]] <- list(
      data = data_name, n = n, x = I(x),
      fits = lapply(fixture_functions, function(fun) I(as.numeric(fun(x))))
    )
  }
}
write_out(fixtures, "fixtures.json")

# Benchmarks: the measurements behind the charts and tables of the slides
series <- function(dt) {
  dt <- dt[!is.na(median)][order(N)]
  list(N = I(dt$N), seconds = I(dt$median), kilobytes = I(dt$kilobytes))
}
by_data <- function(dt) lapply(split(dt, by = "DATA"), series)

# linear functions, 10 runs (src/_best), plus quadprog at small N (src/_report)
best <- meas[DATA != "overall"]
quadprog_small <- readRDS("src/_report/data/figure-data.rds")$measurements

# one linear, two quadratic and one cubic function, from their own directory
complexity <- lapply(
  c(monotone = "monotone", stats = "stats", iso = "iso", quadprog = "quadprog"),
  function(dir_name) {
    dt <- readRDS(glue("src/{dir_name}/data/figure-data.rds"))$measurements
    by_data(dt[PKG == dir_name & DATA %in% c("up", "down")])
  }
)

write_out(list(
  best = lapply(split(best, by = "PKG"), by_data),
  quadprog_small = by_data(quadprog_small),
  complexity = complexity,
  largest_n = print_largest_n(),
  time_at_n = print_time_at_n()
), "benchmarks.json")
