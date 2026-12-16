library(ggplot2)

# Figure of the label position problem. Labels are aligned along x, in `bounds`,
# and their boxes are in `box` along y. `curve_x` is where each curve starts
label_plot <- function(target, half_size, bounds, box, curve_x, vertical) {
  # label centers x_i, computed with the algorithm of the article
  n <- length(target)
  lower <- cumsum(c(bounds[1], half_size[-n]) + half_size)
  upper <- bounds[2] - half_size[n] - lower[n]
  center <- pmin(pmax(monotone::monotone(target - lower), 0), upper) + lower
  d <- data.frame(i = 1:n, target, half_size, center, curve_x)
  # text in the same size as the article
  text <- function(...) geom_text(..., size = 10 / .pt)
  ggplot(d) +
    # frame of the plotting area, without grid
    theme_bw(base_size = 10) +
    theme(
      panel.grid = element_blank(), aspect.ratio = 0.75,
      axis.text = element_text(size = 10, color = "black")
    ) +
    # grey box of each label, from x_i - h_i to x_i + h_i
    geom_rect(
      aes(xmin = center - half_size, xmax = center + half_size),
      ymin = box[1], ymax = box[2], fill = "grey90", color = "black"
    ) +
    # curve which ends at the target t_i
    geom_path(
      aes(
        target + (curve_x - target) * (1 - cos(pi * s)) / 2,
        box[2] + (4.3 - box[2]) * s,
        group = i
      ),
      data = merge(d, data.frame(s = seq(0, 1, length.out = 50)))
    ) +
    # arrow of the half size h_i, from the center to the edge of the box
    geom_segment(
      aes(center, box[1] - 0.2, xend = center + half_size),
      arrow = arrow(length = unit(0.04, "in"), ends = "both")
    ) +
    # name h_i, under the arrow
    text(aes(
      center + half_size / 2, box[1] - 0.5, label = paste0("$h_", i, "$")
    )) +
    # red dot of the center x_i, on the edge of the box
    geom_point(aes(center, box[2]), color = "red", size = 2.2) +
    # name x_i, in the middle of the box
    text(aes(center, mean(box), label = paste0("$x_", i, "$")), color = "red") +
    # black dot of the target t_i, at the end of the curve
    geom_point(aes(target, box[2]), size = 1.1) +
    # name t_i, on the side of the target which is opposite to the center
    text(aes(
      target + ifelse(target > center, -0.22, 0.22), box[2] + 0.25,
      label = paste0("$t_", i, "$")
    )) +
    # axis of the labels, with only the two bounds as ticks
    scale_x_continuous(
      NULL, limits = bounds, expand = c(0, 0), breaks = bounds,
      labels = c("$\\underline B$", "$\\overline B$")
    ) +
    # other axis, without ticks
    scale_y_continuous(NULL, limits = c(0, 5), expand = 0, breaks = NULL) +
    # labels aligned vertically: swap the two axes
    if (vertical) coord_flip()
}

# Write the figure as TikZ code, which is input by latex/article/report.tex
save_tikz <- function(name, ...) {
  tikzDevice::tikz(
    paste0("latex/article/figures/figure-label-notation-", name, ".tex"),
    width = 3.1, height = 2.5
  )
  print(label_plot(...))
  dev.off()
}

# (a) Horizontal: labels 1 and 2 overlap at their targets
save_tikz(
  "horizontal", target = c(1.75, 2.2, 4.3), half_size = c(0.6, 0.5, 0.35),
  bounds = c(0, 6), box = c(0.9, 1.5), curve_x = c(1.2, 2.7, 3.6),
  vertical = FALSE
)
# (b) Vertical: labels 2 and 3 overlap at their targets
save_tikz(
  "vertical", target = c(1, 2.75, 2.95), half_size = c(0.3, 0.3, 0.3),
  bounds = c(0, 4.5), box = c(0.9, 2.3), curve_x = c(1.5, 2.2, 3.9),
  vertical = TRUE
)
