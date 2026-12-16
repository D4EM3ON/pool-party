source("src/_common/plots.r")

# text size in points (ggplot2 default is 11)
text_size <- 13

function_names <- c(
  monotone = "monotone::monotone()",
  stats = "stats::isoreg()",
  iso = "Iso::pava()",
  quadprog = "quadprog::solve.QP()",
  logcondens = "logcondens::isoMean()",
  fdrtool = "fdrtool::monoreg()"
)
function_colors <- setNames(
  c("#0072B2", "#009E73", "#D55E00", "#E69F00", "#F0E442", "#005100"),
  function_names
)

# Measurements and references of `packages` on `data_names`, each package
# being read from the data of `dirs`
read_refs <- function(packages, data_names, dirs = packages) {
  aref_list <- Map(function(package_name, dir_name) {
    ares <- readRDS(glue("src/{dir_name}/data/figure-data.rds"))
    ares$measurements <- ares$measurements[
      PKG == package_name & DATA %in% data_names & !is.na(median)
    ]
    make_references(ares)
  }, packages, dirs)
  lapply(c(meas = "measurements", refs = "references"), function(name) {
    rbindlist(lapply(aref_list, `[[`, name), fill = TRUE)[
      , Function := factor(function_names[PKG], function_names[packages])
    ]
  })
}

# Plot the measurements, one color per function, with the reference lines of
# `refs` and a grey line at the time limit of `seconds`. The functions are named
# in the legend, or on the plot, to the right of the end of their line, if
# `legend = FALSE`.
article_dir <- "latex/article/figures"
save_plot <- function(
  name, meas, refs, facet = NULL, legend = TRUE, seconds = 1, ylab = "",
  xlab = "Number of labels (n)", width = 8, height = 4,
  dir = "src/_report/figures"
) {
  # lowercase n, exponents as superscripts (n², n³)
  refs <- copy(refs)[
    , label := chartr("23N", "²³n", gsub("^", "", fun.name, fixed = TRUE))
  ]
  png(
    glue("{dir}/{name}.png"),
    width = width, height = height, units = "in", res = 200
  )
  print(
    ggplot(mapping = aes(N)) +
      facet +
      theme_bw(base_size = text_size) +
      theme(legend.position = if (legend) "bottom" else "none") +
      geom_hline(
        aes(yintercept = seconds),
        color = "grey",
        data = data.frame(seconds, unit = "seconds")
      ) +
      geom_ribbon(
        aes(ymin = min, ymax = max, fill = Function),
        alpha = 0.3,
        data = meas[unit == "seconds"]
      ) +
      geom_line(aes(y = empirical, color = Function), linewidth = 2, data = meas) +
      geom_line(
        aes(y = reference, group = Function),
        color = "violet", linewidth = 1, data = refs
      ) +
      directlabels::geom_dl(
        aes(y = reference, label.group = Function, label = label),
        color = "violet", data = refs,
        method = list(cex = text_size / 11, "bottom.polygons")
      ) +
      (if (!legend) {
        directlabels::geom_dl(
          aes(y = empirical, label = Function, color = Function),
          data = meas,
          method = list(cex = text_size / 11 * 0.7, "last.polygons")
        )
      }) +
      scale_color_manual("Function", values = function_colors) +
      scale_fill_manual("Function", values = function_colors) +
      scale_y_log10(ylab) +
      # room to the right of the lines for the names of the functions
      scale_x_log10(
        xlab,
        breaks = 10^seq(1, 7, by = 2),
        expand = expansion(c(0.05, if (legend) 0.05 else 0.75))
      )
  )
  dev.off()
}

# Time on up and down, with one N and one N² reference per dataset: N from the
# fastest function (largest N reached), N² from the slowest (smallest N reached)
d <- lapply(
  read_refs(c("iso", "stats", "monotone"), c("up", "down")),
  function(dt) dt[unit == "seconds"]
)
max_n <- d$meas[, .(max_n = max(N)), by = .(DATA, PKG)]
shown_refs <- rbind(
  max_n[, .(PKG = PKG[which.max(max_n)], fun.name = "N"), by = DATA],
  max_n[, .(PKG = PKG[which.min(max_n)], fun.name = "N^2"), by = DATA]
)
save_plot(
  "figure-up-down-ref",
  d$meas,
  d$refs[shown_refs, on = .(DATA, PKG, fun.name)],
  facet = facet_grid(. ~ DATA, labeller = label_both),
  legend = FALSE,
  ylab = "seconds",
  dir = article_dir
)

# Same figure, with the datasets named in French
data_fr <- c(up = "montantes", down = "descendantes")
d_fr <- lapply(
  list(meas = d$meas, refs = d$refs[shown_refs, on = .(DATA, PKG, fun.name)]),
  function(dt) copy(dt)[, Données := data_fr[DATA]]
)
save_plot(
  "figure-up-down-ref-fr",
  d_fr$meas,
  d_fr$refs,
  facet = facet_grid(. ~ Données, labeller = label_both),
  legend = FALSE,
  ylab = "seconds",
  xlab = "Nombre d'étiquettes"
)

# Space and time on up of a linear, a quadratic and a cubic function
d <- read_refs(c("monotone", "stats", "quadprog"), "up")
shown_refs <- data.table(
  PKG = c("monotone", "quadprog", "monotone", "stats", "quadprog"),
  unit = c("kilobytes", "kilobytes", "seconds", "seconds", "seconds"),
  fun.name = c("N", "N^2", "N", "N^2", "N^3")
)
save_plot(
  "figure-complexity-worst-ref",
  d$meas,
  d$refs[shown_refs, on = .(PKG, unit, fun.name)],
  facet = facet_wrap(~unit, scales = "free"),
  legend = FALSE,
  dir = article_dir
)

# Same figure, with the x axis named in French
save_plot(
  "figure-complexity-worst-ref-fr",
  d$meas,
  d$refs[shown_refs, on = .(PKG, unit, fun.name)],
  facet = facet_wrap(~unit, scales = "free"),
  legend = FALSE,
  xlab = "Nombre d'étiquettes"
)

# Time on labels of three linear functions, with the time limit used for the
# largest N of the linear functions table
d <- lapply(
  read_refs(c("logcondens", "fdrtool", "monotone"), "labels", dirs = "_best"),
  function(dt) dt[unit == "seconds"]
)
save_plot(
  "figure-linear-ref",
  d$meas,
  d$refs[PKG == "monotone" & fun.name == "N"],
  seconds = 0.01, ylab = "seconds", width = 7, height = 4.5,
  dir = article_dir
)

# Time on labels of a cubic and a linear function
d <- lapply(
  read_refs(c("quadprog", "monotone"), "labels"),
  function(dt) dt[unit == "seconds"]
)
shown_refs <- data.table(
  PKG = c("quadprog", "monotone"),
  fun.name = c("N^3", "N")
)
save_plot(
  "figure-quadprog-monotone-ref",
  d$meas,
  d$refs[shown_refs, on = .(PKG, fun.name)],
  legend = FALSE, ylab = "seconds", width = 7, height = 4.5
)
