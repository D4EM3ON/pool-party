# Paper Comparison

| Function | Busing 2022?\* | Mair 2009? |
| :-: | :-: | :-: |
| `cir::oldPAVA()` | no | yes |
| `clue:::pava()` | no | yes |
| `density_friendly_pava()` | $N$ | no |
| `directlabels::isoreg_dp()` | no | no |
| `fdrtool::monoreg()` | $N$ | yes |
| `Iso::pava()` | $N^2$ | yes |
| `intcox:::intcox.pavaC()` | no | yes |
| `isotone::gpava()` | no | no |
| `jbkpava()` | $N$ | no |
| `logcondens::isoMean()` | no | yes |
| `monotone::legacy(number = 3)` (`amalgm()`) | $N^2$ | no |
| `monotone::legacy(number = 1)` (`fitm()`) | $N$ | no |
| `monotone::legacy(number = 11)` (`inplace_pava()`) | $N$ | no |
| `monotone::legacy(number = 10)` (`linear_pava()`) | $N^2$ | no |
| `monotone::legacy(number = 4)` (`pav()`) | $N^2$ | no |
| `monotone::legacy(number = 9)` (`pooled_pava()`) | $N$ | no |
| `monotone::monotone()` | $N$ | no |
| `orthoMTL::nnmaxheap_C()` | no | no |
| `sklearn.isotonic.isotonic_regression` | no | no |
| `scipy.optimize.isotonic_regression` | no | no |
| `SAGx::pava()` | no | yes |
| `quadprog::solve.QP()` | no | no |
| `sandwich::pava.blocks()` | no | yes |
| `sffdr::monoSmooth_pava()` | no | no |
| `smacof:::pavasmacof()` | no | yes |
| `smacof:::wmonreg()` | $N^2$ | no |
| `stats::isoreg()` | $N^2$ | yes |
| `spsurvey::isotonic()` | $N^2$ | no |
| `TabICL2:::.pava_single()` | no | no |
| `toxstats:::pava()` | no | no |
| `UniIsoRegression::reg_1d()` | $N$ | no |

\* If present, will represent the big O notation that was used in the paper

For the three different functions that were present in both papers, here are more detailed results about them, compared to their `monotone::legacy` implementation. It is to be noted however that even if the results differ, it is only in orders of constants times their complexity ($c \cdot O(f(n))$), $O(f(n))$ being unchanged overall.

#### `fdrtool`:
The legacy implementation, for every dataset we put it through, was always faster and took up less memory than the original implementation:
![alt text](../entries/images/image-40.png)

#### `iso`:
This package was a bit more split: functions from the original implementation usually took up less memory, with the exception of the cliff dataset and the up-only dataset, while the legacy implementation was faster in every case except for the up then down dataset.
![alt text](../entries/images/image-41.png)

#### `stats`:
Memory-wise, the original implementation takes up less memory than the legacy version for every dataset, while the legacy implementation is faster for every dataset except for the up-only data.
![alt text](../entries/images/image-60.png)


# Busing (2022) Table 2 - extended

| Implementation | Year | Original language | Allows weights | Auxiliary floats | Auxiliary integers | Direct updates | Forward checks | Backward checks |
| :-- | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| `fitm()` | 1964 | Fortran | Yes | $n$ | $n$ | No | 1 | $k$ |
| `wmrmnh()` | 1978 | Fortran | Yes | - | - | Yes | 1 | $k$ |
| `amalgm()` | 1980 | Fortran | Yes | $2n$ | - | No | 1 | $k$ |
| `pav()` | 1984 | Fortran | Yes | $4n$ | $n$ | No | 1 | 0 |
| `isoreg()` | 1995 | C | No | $n$ | - | Yes | $k$ | 0 |
| `isopava()` | 1997 | Fortran | Yes | - | $n$ | Yes | 1 | 0 |
| `isotonic()` | 2001 | C | No | - | - | Yes | $k$ | 0 |
| `isomean()` | 2010 | C | Yes | $2n$ | $n$ | No | 0 | $k$ |
| `pooledpava()` | 2013 | Python | Yes | $2n$ | $n$ | No | 0 | $k$ |
| `linearpava()` | 2014 | Julia | Yes | - | - | Yes | $k$ | 0 |
| `inplacepava()` | 2016 | Python | Yes | - | $n$ | No | 1 | $k$ |
| `mdpava()` | 2016 | C++ | No | $n$ | $n$ | No | 1 | $k$ |
| `reg1dl2()` | 2017 | C++ | Yes | $3n$ | $2n$ | No | 0 | $k$ |
| `jbkpava()` | 2017 | C | Yes | $2n$ | $3n$ | No | 1 | $k$ |
| `monotone()` | 2019 | C | Yes | - | $n$ | No | $k$ | $k$ |
| `intcox()` | 2007 | C | Yes | $2n$ | $n$ | No | 0 | $k$ |
| `isoreg_dp()` | 2026 | C++ | Yes\*\* | - | $n$ | No | 0 | $k$ |
| `isoMean()` (`logcondens`)\* | 2006 | R | Yes | $3n$ | - | No | 0 | $k$ |
| `nnmaxheap_C()` (`orthoMTL`)\* | 2026 | R | No | $2n$ | - | No | 0 | $k$ |
| `monoSmooth_pava()` (`sffdr`) | 2026 | C++ | No | $4n$ | $2n$ | No | 0 | $k$ |

\* For these two R functions, $n$ of the auxiliary floats hold block indices, as their index vectors are stored as doubles in R.

\*\* The original `directlabels::isoreg_dp()` does not allow weights. This row describes `isoreg_dp_weights()`, the weighted C version of it in `monotone.iterations`.