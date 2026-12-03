source("src/_common/plots.r")

ares <- readRDS("src/_best/data/figure-data.rds")
meas <- ares$measurements[!is.na(median)]

# Overall: at each N, the mean time of each function over the datasets, keeping
# only the N reached on every dataset
overall <- meas[, .(
  median = mean(median), min = mean(min), max = mean(max),
  kilobytes = mean(kilobytes), n_ds = .N
), by = .(PKG, N)][n_ds == uniqueN(meas$DATA)][, DATA := "overall"]
meas <- rbind(meas, overall, fill = TRUE)

# Largest N each function can process in `seconds`, per dataset and overall
print_largest_n <- function(seconds = 0.01) {
  long <- rbindlist(lapply(split(meas, by = "DATA"), function(meas_data) {
    ares_data <- ares
    ares_data$measurements <- meas_data[, `:=`(expr.name = PKG, expr.grid = PKG)]
    apred <- predict(make_references(ares_data), seconds = seconds)
    apred$prediction[unit == "seconds", .(PKG = expr.name, N = round(N))]
  }), idcol = "DATA")
  wide <- dcast(long, PKG ~ DATA, value.var = "N")[order(-overall)]
  # same column order as the table of the report
  data_order <- c("up_down", "up", "down", "cliff", "labels", "normal", "overall")
  print(setcolorder(wide, c("PKG", data_order)))
}

# Median time in microseconds at the measured N closest to each of `n_values`,
# with quadprog::solve.QP() added from the data of src/_report/data.r
print_time_at_n <- function(n_values = 10^(0:2), data_name = "labels") {
  quadprog <- readRDS("src/_report/data/figure-data.rds")$measurements
  meas <- rbind(meas, quadprog, fill = TRUE)
  measured_n <- unique(meas$N)
  closest_n <- sapply(n_values, function(n) {
    measured_n[which.min(abs(measured_n - n))]
  })
  times <- meas[DATA == data_name & N %in% closest_n]
  times[, microseconds := round(median * 1e6, 2)]
  wide <- dcast(times, PKG ~ N, value.var = "microseconds")
  print(wide[order(wide[[ncol(wide)]])])
}

print_largest_n()
print_time_at_n()
