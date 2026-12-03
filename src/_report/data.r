source("src/_common/data.r")

# quadprog::solve.QP() is not part of _best, so it is measured here with the
# same settings up to N = 101, for the small N table of the report
package_names <- "_report"
isotonic_functions <- list(
  quadprog = function(target) {
    k <- length(target)
    if (k < 2) return(target)
    identity <- diag(rep(1, k))
    ik <- diag(rep(1, k - 1))
    a <- rbind(0, ik) - rbind(ik, 0)
    b0 <- rep(0, k - 1)
    sol <- quadprog::solve.QP(identity, target, a, b0)
    sol$solution
  }
)

make_data(
  package_names,
  isotonic_functions,
  add_n = 1,
  max_n = 100,
  keep_result = FALSE,
  reps = 10
)
